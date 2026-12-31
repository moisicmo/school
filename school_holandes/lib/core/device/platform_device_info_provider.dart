import 'dart:io';

import 'package:school_holandes/core/config/app_config.dart';
import 'package:school_holandes/core/device/device_info.dart';

class PlatformDeviceInfoProvider implements DeviceInfoProvider {
  const PlatformDeviceInfoProvider();

  @override
  DeviceInfo read() {
    return DeviceInfo(
      platform: DevicePlatforms.android,
      pushPlatform: Platform.isIOS
          ? DevicePlatforms.ios
          : DevicePlatforms.android,
      description: Platform.operatingSystem,
      osVersion: Platform.operatingSystemVersion,
      appVersion: AppConfig.appVersion,
    );
  }
}
