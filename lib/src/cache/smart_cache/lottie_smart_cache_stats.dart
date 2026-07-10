/// Live metrics reported by [SmartCache].
class SmartCacheStats {
  const SmartCacheStats({
    this.memoryHits = 0,
    this.memoryMisses = 0,
    this.diskHits = 0,
    this.diskMisses = 0,
    this.memoryUsageBytes = 0,
    this.diskUsageBytes = 0,
    this.memoryEntryCount = 0,
    this.diskEntryCount = 0,
  });

  /// Number of compositions served from the in-memory cache.
  final int memoryHits;

  /// Number of composition lookups that were not found in memory.
  final int memoryMisses;

  /// Number of compositions restored from disk.
  final int diskHits;

  /// Number of disk lookups that did not find a cached entry.
  final int diskMisses;

  /// Estimated bytes currently used by the in-memory cache.
  final int memoryUsageBytes;

  /// Bytes currently used on disk.
  final int diskUsageBytes;

  /// Number of compositions stored in memory.
  final int memoryEntryCount;

  /// Number of entries stored on disk.
  final int diskEntryCount;

  /// Total cache hits across memory and disk tiers.
  int get cacheHits => memoryHits + diskHits;

  /// Total cache misses before loading from the original source.
  int get cacheMisses => memoryMisses;

  /// Combined memory and disk usage in bytes.
  int get totalUsageBytes => memoryUsageBytes + diskUsageBytes;

  SmartCacheStats copyWith({
    int? memoryHits,
    int? memoryMisses,
    int? diskHits,
    int? diskMisses,
    int? memoryUsageBytes,
    int? diskUsageBytes,
    int? memoryEntryCount,
    int? diskEntryCount,
  }) {
    return SmartCacheStats(
      memoryHits: memoryHits ?? this.memoryHits,
      memoryMisses: memoryMisses ?? this.memoryMisses,
      diskHits: diskHits ?? this.diskHits,
      diskMisses: diskMisses ?? this.diskMisses,
      memoryUsageBytes: memoryUsageBytes ?? this.memoryUsageBytes,
      diskUsageBytes: diskUsageBytes ?? this.diskUsageBytes,
      memoryEntryCount: memoryEntryCount ?? this.memoryEntryCount,
      diskEntryCount: diskEntryCount ?? this.diskEntryCount,
    );
  }

  @override
  String toString() {
    return 'SmartCacheStats('
        'hits: $cacheHits, '
        'misses: $cacheMisses, '
        'memory: $memoryUsageBytes bytes, '
        'disk: $diskUsageBytes bytes)';
  }
}
