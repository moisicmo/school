import 'package:school_holandes/core/device/device_info.dart';
import 'package:school_holandes/core/device/device_info_json.dart';

class ActivationRequestModel {
  const ActivationRequestModel({
    required this.email,
    required this.phone,
    required this.newPassword,
    required this.device,
  });

  final String email;
  final String phone;
  final String newPassword;
  final DeviceInfo device;

  static const _emailKey = 'correo';
  static const _phoneKey = 'celular';
  static const _newPasswordKey = 'claveNueva';
  static const _deviceKey = 'dispositivo';

  Map<String, dynamic> toJson() {
    return {
      _emailKey: email,
      _phoneKey: phone,
      _newPasswordKey: newPassword,
      _deviceKey: DeviceInfoJson.from(device),
    };
  }
}
