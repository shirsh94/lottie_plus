import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'lottie_smart_disk_store.dart';

class _DiskEntry {
  _DiskEntry({
    required this.fileName,
    required this.sizeBytes,
    required this.lastAccessMillis,
  });

  final String fileName;
  int sizeBytes;
  int lastAccessMillis;
}

class IoLottieSmartDiskStore implements LottieSmartDiskStore {
  IoLottieSmartDiskStore({this.rootDirectory});

  Directory? rootDirectory;
  Directory? _directory;
  final _entries = <String, _DiskEntry>{};
  var _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    _directory =
        rootDirectory ??
        Directory(
          p.join(
            (await getTemporaryDirectory()).path,
            'lottie_plus_smart_cache',
          ),
        );
    if (!_directory!.existsSync()) {
      await _directory!.create(recursive: true);
    }
    await _scanExistingEntries();
    _initialized = true;
  }

  Future<void> _scanExistingEntries() async {
    _entries.clear();
    final directory = _directory;
    if (directory == null || !directory.existsSync()) {
      return;
    }

    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File || !entity.path.endsWith('.bin')) {
        continue;
      }
      final fileName = p.basename(entity.path);
      final key = fileName.substring(0, fileName.length - 4);
      final stat = await entity.stat();
      _entries[key] = _DiskEntry(
        fileName: fileName,
        sizeBytes: stat.size,
        lastAccessMillis: stat.accessed.millisecondsSinceEpoch,
      );
    }
  }

  File _fileFor(String key) {
    final directory = _directory!;
    final fileName = _entries[key]?.fileName ?? '${_safeFileName(key)}.bin';
    return File(p.join(directory.path, fileName));
  }

  String _safeFileName(String key) {
    return key.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  }

  @override
  Future<Uint8List?> read(String key) async {
    await initialize();
    final entry = _entries[key];
    if (entry == null) {
      return null;
    }
    final file = _fileFor(key);
    if (!file.existsSync()) {
      _entries.remove(key);
      return null;
    }
    final bytes = await file.readAsBytes();
    entry.lastAccessMillis = DateTime.now().millisecondsSinceEpoch;
    return Uint8List.fromList(bytes);
  }

  @override
  Future<void> write(
    String key,
    Uint8List bytes, {
    required bool compression,
  }) async {
    await initialize();
    final fileName = '${_safeFileName(key)}.bin';
    final file = File(p.join(_directory!.path, fileName));
    final payload = compression
        ? Uint8List.fromList(GZipEncoder().encode(bytes) ?? bytes)
        : bytes;
    await file.writeAsBytes(payload, flush: true);
    _entries[key] = _DiskEntry(
      fileName: fileName,
      sizeBytes: payload.length,
      lastAccessMillis: DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<void> delete(String key) async {
    await initialize();
    final entry = _entries.remove(key);
    if (entry == null) {
      return;
    }
    final file = File(p.join(_directory!.path, entry.fileName));
    if (file.existsSync()) {
      await file.delete();
    }
  }

  @override
  Future<void> clear() async {
    await initialize();
    for (final entry in _entries.values.toList()) {
      final file = File(p.join(_directory!.path, entry.fileName));
      if (file.existsSync()) {
        await file.delete();
      }
    }
    _entries.clear();
  }

  @override
  Future<int> totalSizeBytes() async {
    await initialize();
    return _entries.values.fold<int>(0, (sum, entry) => sum + entry.sizeBytes);
  }

  @override
  Future<List<String>> keysSortedByAccess() async {
    await initialize();
    final keys = _entries.keys.toList()
      ..sort((a, b) {
        return _entries[a]!.lastAccessMillis.compareTo(
          _entries[b]!.lastAccessMillis,
        );
      });
    return keys;
  }
}

LottieSmartDiskStore createLottieSmartDiskStore() {
  if (kIsWeb) {
    return _NoopLottieSmartDiskStore();
  }
  return IoLottieSmartDiskStore();
}

class _NoopLottieSmartDiskStore implements LottieSmartDiskStore {
  @override
  Future<void> clear() async {}

  @override
  Future<void> delete(String key) async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<Uint8List?> read(String key) async => null;

  @override
  Future<List<String>> keysSortedByAccess() async => const [];

  @override
  Future<int> totalSizeBytes() async => 0;

  @override
  Future<void> write(
    String key,
    Uint8List bytes, {
    required bool compression,
  }) async {}
}
