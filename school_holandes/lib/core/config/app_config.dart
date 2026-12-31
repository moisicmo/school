import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig._();

  static const appVersion = '1.0.0';

  static const webBaseUrl = String.fromEnvironment(
    'WEB_BASE_URL',
    defaultValue: 'http://localhost:5173',
  );

  static const versionPath = '/version.json';
  static const privacyPath = '/privacidad';
  static const deleteAccountPath = '/eliminar-cuenta';

  static const useRealPush = bool.fromEnvironment(
    'USE_REAL_PUSH',
    defaultValue: false,
  );

  static const useRealAuth = bool.fromEnvironment('USE_REAL_AUTH');

  static const useFakeAuth = useFakeBackend && !useRealAuth;

  static const useFakeBackend = bool.fromEnvironment(
    'USE_FAKE_BACKEND',
    defaultValue: !kReleaseMode,
  );
}
