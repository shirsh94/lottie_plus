import 'dart:typed_data';
import '../../core/composition.dart';

/// Shared cache contract used by Lottie providers.
abstract class LottieCompositionCache {
  /// Returns a cached [LottieComposition] for [key] or loads it with [loader].
  ///
  /// [sourceBytes] can be provided so disk-backed caches can persist the raw
  /// animation bytes without reloading from the network or asset bundle.
  ///
  /// [restoreFromBytes] is used when a disk entry is found so providers can
  /// rebuild image and font dependencies from cached raw bytes.
  Future<LottieComposition> putIfAbsent(
    Object key,
    Future<LottieComposition> Function() loader, {
    Uint8List? sourceBytes,
    Future<LottieComposition> Function(Uint8List bytes)? restoreFromBytes,
  });

  /// Removes every cached entry.
  void clear();

  /// Removes a single cached entry.
  bool evict(Object key);

  /// Number of entries currently stored in memory.
  int get count;
}
