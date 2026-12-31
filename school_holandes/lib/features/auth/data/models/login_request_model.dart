import 'package:school_holandes/core/device/device_info.dart';
import 'package:school_holandes/core/device/device_info_json.dart';

class LoginRequestModel {
  const LoginRequestModel({
    required this.username,
    required this.password,
    required this.device,
  });

  final String username;
  final String password;
  final DeviceInfo device;

  static const _usernameKey = 'usuario';
  static const _passwordKey = 'clave';
  static const _deviceKey = 'dispositivo';

  Map<String, dynamic> toJson() {
    return {
      _usernameKey: username,
      _passwordKey: password,
      _deviceKey: DeviceInfoJson.from(device),
    };
  }
}
