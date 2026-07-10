import 'dart:typed_data';

abstract class LottieSmartDiskStore {
  Future<void> initialize();

  Future<Uint8List?> read(String key);

  Future<void> write(String key, Uint8List bytes, {required bool compression});

  Future<void> delete(String key);

  Future<void> clear();

  Future<int> totalSizeBytes();

  Future<List<String>> keysSortedByAccess();
}
