/// Size helpers for configuring [SmartCache] limits.
extension LottieCacheSize on int {
  /// Bytes in kilobytes.
  int get kb => this * 1024;

  /// Bytes in megabytes.
  int get mb => this * 1024 * 1024;

  /// Bytes in gigabytes.
  int get gb => this * 1024 * 1024 * 1024;
}

/// Size helpers for configuring [SmartCache] limits.
extension LottieCacheSizeDouble on double {
  /// Bytes in kilobytes.
  int get kb => (this * 1024).round();

  /// Bytes in megabytes.
  int get mb => (this * 1024 * 1024).round();

  /// Bytes in gigabytes.
  int get gb => (this * 1024 * 1024 * 1024).round();
}
