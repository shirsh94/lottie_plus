import 'dart:typed_data';
import 'lottie_smart_disk_store.dart';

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

LottieSmartDiskStore createLottieSmartDiskStore() {
  return _NoopLottieSmartDiskStore();
}

Uint8List decompressIfNeeded(Uint8List bytes, {required bool compression}) {
  return bytes;
}
