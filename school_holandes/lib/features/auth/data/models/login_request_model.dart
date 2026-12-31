import 'package:school_holandes/core/device/device_info.dart';
import 'package:school_holandes/core/device/device_info_json.dart';

class LoginRequestModel {
  const LoginRequestModel({
    required this.username,
    required this.password,
    required this.device,
    this.closeSessionId,
  });

  final String username;
  final String password;
  final DeviceInfo device;
  final String? closeSessionId;

  static const _usernameKey = 'usuario';
  static const _passwordKey = 'clave';
  static const _deviceKey = 'dispositivo';
  static const _closeSessionKey = 'cerrarSesionId';

  Map<String, dynamic> toJson() {
    return {
      _usernameKey: username,
      _passwordKey: password,
      _deviceKey: DeviceInfoJson.from(device),
      if (closeSessionId != null) _closeSessionKey: closeSessionId,
    };
  }
}
