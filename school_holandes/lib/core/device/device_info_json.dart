import 'package:school_holandes/core/device/device_info.dart';

class DeviceInfoJson {
  const DeviceInfoJson._();

  static const _platformKey = 'plataforma';
  static const _descriptionKey = 'descripcion';
  static const _osVersionKey = 'sistemaOperativo';
  static const _appVersionKey = 'versionApp';
  static const _installationIdKey = 'idInstalacion';

  static Map<String, dynamic> from(DeviceInfo device) {
    return {
      _platformKey: device.platform,
      _descriptionKey: device.description,
      _osVersionKey: device.osVersion,
      _appVersionKey: device.appVersion,
      _installationIdKey: device.installationId,
    };
  }
}
