abstract class FlagsStorage {
  Future<bool> read(String key);

  Future<void> write(String key, {required bool value});
}
