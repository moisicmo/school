class DevicePlatforms {
  const DevicePlatforms._();

  static const android = 'ANDROID';
  static const ios = 'IOS';
}

class DeviceInfo {
  const DeviceInfo({
    required this.platform,
    required this.pushPlatform,
    required this.description,
    required this.osVersion,
    required this.appVersion,
    this.installationId,
  });

  final String platform;
  final String pushPlatform;
  final String description;
  final String osVersion;
  final String appVersion;
  final String? installationId;
}

abstract class DeviceInfoProvider {
  DeviceInfo read();
}
