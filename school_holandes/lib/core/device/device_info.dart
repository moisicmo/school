class DevicePlatforms {
  const DevicePlatforms._();

  static const android = 'ANDROID';
}

class DeviceInfo {
  const DeviceInfo({
    required this.platform,
    required this.description,
    required this.osVersion,
    required this.appVersion,
    this.installationId,
  });

  final String platform;
  final String description;
  final String osVersion;
  final String appVersion;
  final String? installationId;
}

abstract class DeviceInfoProvider {
  DeviceInfo read();
}
