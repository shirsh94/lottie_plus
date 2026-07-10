import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import '../../core/composition.dart';
import '../../providers/asset_provider.dart';
import '../../providers/file_provider.dart';
import '../../providers/lottie_provider.dart';
import '../../providers/memory_provider.dart';
import '../../providers/network_provider.dart';
import 'disk_store_stub.dart'
    if (dart.library.io) 'disk_store_io.dart';
import 'lottie_smart_disk_store.dart';
import 'lottie_composition_cache.dart';
import 'lottie_smart_cache_stats.dart';

/// Advanced composition cache with memory and disk tiers, metrics, and cleanup.
///
/// Install a smart cache globally to make every Lottie provider benefit from it:
///
/// ```dart
/// SmartCache.install(
///   SmartCache(
///     memory: 50.mb,
///     disk: 500.mb,
///     enablePreload: true,
///     compression: true,
///     onStatsChanged: (stats) {
///       debugPrint('hits=${stats.cacheHits} misses=${stats.cacheMisses}');
///     },
///   ),
/// );
/// ```
///
/// Preload animations before they are shown:
///
/// ```dart
/// await SmartCache.instance?.preload([
///   AssetLottie('assets/loading.json'),
///   AssetLottie('assets/success.json'),
/// ]);
/// ```
class SmartCache implements LottieCompositionCache {
  SmartCache({
    int? memory,
    int? disk,
    this.enablePreload = false,
    this.compression = true,
    this.autoCleanup = true,
    this.onStatsChanged,
    LottieSmartDiskStore? diskStore,
  }) : memoryLimitBytes = memory ?? (50 * 1024 * 1024),
       diskLimitBytes = disk ?? (500 * 1024 * 1024),
       _diskStore = diskStore ?? createLottieSmartDiskStore();

  /// Maximum in-memory cache size in bytes.
  final int memoryLimitBytes;

  /// Maximum on-disk cache size in bytes.
  final int diskLimitBytes;

  /// Persist loaded compositions to disk eagerly and allow [preload].
  final bool enablePreload;

  /// Compress raw animation bytes before writing them to disk.
  final bool compression;

  /// Automatically evict least-recently-used entries when limits are exceeded.
  final bool autoCleanup;

  /// Called whenever cache statistics change.
  final ValueChanged<SmartCacheStats>? onStatsChanged;

  static SmartCache? _instance;

  /// The currently installed smart cache, if any.
  static SmartCache? get instance => _instance;

  /// Installs [cache] as the active composition cache for all providers.
  static void install(SmartCache cache) {
    _instance = cache;
    activeLottieCache = cache;
    stageLottieSourceBytes = cache.stageSourceBytes;
    unawaited(cache._ensureReady());
  }

  /// Restores the default in-memory [LottieCache].
  static void uninstall() {
    _instance = null;
    activeLottieCache = sharedLottieCache;
    stageLottieSourceBytes = null;
  }

  final LottieSmartDiskStore _diskStore;
  final Map<Object, Future<LottieComposition>> _pending =
      <Object, Future<LottieComposition>>{};
  final LinkedHashMap<Object, _MemoryEntry> _memory =
      LinkedHashMap<Object, _MemoryEntry>();
  final Map<Object, Uint8List> _sourceBytes = <Object, Uint8List>{};
  SmartCacheStats _stats = const SmartCacheStats();
  Future<void>? _ready;

  /// Current cache statistics.
  SmartCacheStats get stats => _stats;

  Future<void> _ensureReady() {
    return _ready ??= _diskStore.initialize().then((_) {
      return _refreshDiskStats();
    });
  }

  @override
  int get count => _memory.length;

  String _diskKeyFor(Object key) {
    if (key is AssetLottie) {
      return 'asset:${key.keyName}';
    }
    if (key is NetworkLottie) {
      return 'network:${key.url}';
    }
    if (key is FileLottie) {
      // On web, FileLottie.file is just Object, so we use toString as fallback
      return 'file:$key';
    }
    if (key is MemoryLottie) {
      return 'memory:${key.hashCode}';
    }
    return key.toString();
  }

  int _estimateMemoryBytes(LottieComposition composition, Uint8List? sourceBytes) {
    var bytes = sourceBytes?.length ?? 0;
    for (final image in composition.images.values) {
      final loaded = image.loadedImage;
      if (loaded != null) {
        bytes += loaded.width * loaded.height * 4;
      }
    }
    return bytes == 0 ? 1 : bytes;
  }

  void _touchMemory(Object key, _MemoryEntry entry) {
    _memory.remove(key);
    _memory[key] = entry;
  }

  void _setStats(SmartCacheStats stats) {
    _stats = stats;
    onStatsChanged?.call(stats);
  }

  void _notifyStats() {
    onStatsChanged?.call(_stats);
  }

  Future<void> _refreshDiskStats() async {
    final diskUsage = await _diskStore.totalSizeBytes();
    final diskEntries = (await _diskStore.keysSortedByAccess()).length;
    _setStats(
      _stats.copyWith(
        diskUsageBytes: diskUsage,
        diskEntryCount: diskEntries,
      ),
    );
  }

  Future<void> _enforceMemoryLimit() async {
    if (!autoCleanup) {
      return;
    }
    while (_memory.isNotEmpty &&
        _stats.memoryUsageBytes > memoryLimitBytes) {
      final oldestKey = _memory.keys.first;
      final removed = _memory.remove(oldestKey);
      _sourceBytes.remove(oldestKey);
      if (removed == null) {
        break;
      }
      _setStats(
        _stats.copyWith(
          memoryUsageBytes: mathMax(
            0,
            _stats.memoryUsageBytes - removed.sizeBytes,
          ),
          memoryEntryCount: _memory.length,
        ),
      );
    }
  }

  Future<void> _enforceDiskLimit() async {
    if (!autoCleanup || diskLimitBytes <= 0) {
      return;
    }
    var diskUsage = await _diskStore.totalSizeBytes();
    final keys = await _diskStore.keysSortedByAccess();
    var index = 0;
    while (diskUsage > diskLimitBytes && index < keys.length) {
      await _diskStore.delete(keys[index]);
      diskUsage = await _diskStore.totalSizeBytes();
      index += 1;
    }
    await _refreshDiskStats();
  }

  Future<void> _storeInMemory(
    Object key,
    LottieComposition composition,
    Uint8List? sourceBytes,
  ) async {
    final sizeBytes = _estimateMemoryBytes(composition, sourceBytes);
    _memory[key] = _MemoryEntry(composition: composition, sizeBytes: sizeBytes);
    if (sourceBytes != null) {
      _sourceBytes[key] = sourceBytes;
    }
    _setStats(
      _stats.copyWith(
        memoryUsageBytes: _memory.values.fold<int>(
          0,
          (sum, entry) => sum + entry.sizeBytes,
        ),
        memoryEntryCount: _memory.length,
      ),
    );
    await _enforceMemoryLimit();
  }

  Future<void> _persistToDisk(Object key, Uint8List bytes) async {
    if (diskLimitBytes <= 0) {
      return;
    }
    await _diskStore.write(
      _diskKeyFor(key),
      bytes,
      compression: compression,
    );
    await _enforceDiskLimit();
    await _refreshDiskStats();
  }

  Future<Uint8List?> _readBytesFromDisk(Object key) async {
    if (diskLimitBytes <= 0) {
      return null;
    }
    final payload = await _diskStore.read(_diskKeyFor(key));
    if (payload == null) {
      _setStats(_stats.copyWith(diskMisses: _stats.diskMisses + 1));
      return null;
    }

    _setStats(_stats.copyWith(diskHits: _stats.diskHits + 1));
    return compression
        ? Uint8List.fromList(GZipDecoder().decodeBytes(payload))
        : payload;
  }

  Future<LottieComposition> _loadAndStore(
    Object key,
    Future<LottieComposition> Function() loader, {
    Uint8List? sourceBytes,
  }) async {
    final composition = await loader();
    await _storeInMemory(key, composition, sourceBytes);
    final bytes = sourceBytes ?? _sourceBytes[key];
    if (bytes != null && diskLimitBytes > 0) {
      await _persistToDisk(key, bytes);
    }
    return composition;
  }

  @override
  Future<LottieComposition> putIfAbsent(
    Object key,
    Future<LottieComposition> Function() loader, {
    Uint8List? sourceBytes,
    Future<LottieComposition> Function(Uint8List bytes)? restoreFromBytes,
  }) async {
    await _ensureReady();

    final pending = _pending[key];
    if (pending != null) {
      return pending;
    }

    final cached = _memory[key];
    if (cached != null) {
      _touchMemory(key, cached);
      _setStats(_stats.copyWith(memoryHits: _stats.memoryHits + 1));
      return cached.composition;
    }

    _setStats(
      _stats.copyWith(memoryMisses: _stats.memoryMisses + 1),
    );

    final diskBytes = await _readBytesFromDisk(key);
    if (diskBytes != null) {
      _sourceBytes[key] = diskBytes;
      final restored = await (restoreFromBytes?.call(diskBytes) ??
          LottieComposition.fromBytes(diskBytes));
      await _storeInMemory(key, restored, diskBytes);
      _setStats(_stats.copyWith(memoryHits: _stats.memoryHits + 1));
      return restored;
    }

    if (sourceBytes != null) {
      _sourceBytes[key] = sourceBytes;
    }

    final future = _loadAndStore(
      key,
      loader,
      sourceBytes: sourceBytes ?? _sourceBytes[key],
    );
    _pending[key] = future;
    try {
      return await future;
    } finally {
      _pending.remove(key);
    }
  }

  /// Records raw source bytes for a provider before composition parsing finishes.
  void stageSourceBytes(Object key, Uint8List bytes) {
    _sourceBytes[key] = bytes;
  }

  /// Whether [key] is present in memory or staged source bytes.
  bool contains(Object key) {
    return _memory.containsKey(key) || _sourceBytes.containsKey(key);
  }

  /// Returns staged raw bytes for [key], if available.
  Uint8List? sourceBytesFor(Object key) => _sourceBytes[key];

  /// Checks memory and disk for a cached entry for [key].
  Future<bool> containsCached(Object key) async {
    if (contains(key)) {
      return true;
    }
    await _ensureReady();
    return _readBytesFromDisk(key) != null;
  }

  /// Loads [providers] into the cache ahead of time.
  Future<void> preload(Iterable<LottieProvider> providers) async {
    await _ensureReady();
    for (final provider in providers) {
      await putIfAbsent(provider, () => provider.load());
    }
  }

  /// Runs memory and disk cleanup immediately.
  Future<void> cleanup() async {
    await _ensureReady();
    await _enforceMemoryLimit();
    await _enforceDiskLimit();
    _notifyStats();
  }

  @override
  void clear() {
    _pending.clear();
    _memory.clear();
    _sourceBytes.clear();
    _setStats(
      const SmartCacheStats(),
    );
    unawaited(_diskStore.clear().then((_) => _refreshDiskStats()));
  }

  @override
  bool evict(Object key) {
    final removed = _memory.remove(key) != null;
    _sourceBytes.remove(key);
    if (removed) {
      _setStats(
        _stats.copyWith(
          memoryUsageBytes: _memory.values.fold<int>(
            0,
            (sum, entry) => sum + entry.sizeBytes,
          ),
          memoryEntryCount: _memory.length,
        ),
      );
    }
    unawaited(_diskStore.delete(_diskKeyFor(key)).then((_) => _refreshDiskStats()));
    return removed;
  }
}

class _MemoryEntry {
  const _MemoryEntry({required this.composition, required this.sizeBytes});

  final LottieComposition composition;
  final int sizeBytes;
}

int mathMax(int a, int b) => a > b ? a : b;
