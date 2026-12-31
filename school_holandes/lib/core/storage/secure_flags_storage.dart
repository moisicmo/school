import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:school_holandes/core/storage/flags_storage.dart';

class SecureFlagsStorage implements FlagsStorage {
  SecureFlagsStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _trueValue = 'true';

  final FlutterSecureStorage _storage;

  @override
  Future<bool> read(String key) async {
    return await _storage.read(key: key) == _trueValue;
  }

  @override
  Future<void> write(String key, {required bool value}) {
    return _storage.write(key: key, value: value.toString());
  }
}
