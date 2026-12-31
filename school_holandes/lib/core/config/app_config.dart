class AppConfig {
  const AppConfig._();

  static const appVersion = '1.0.0';

  static const useRealPush = bool.fromEnvironment(
    'USE_REAL_PUSH',
    defaultValue: false,
  );

  static const useFakeBackend = bool.fromEnvironment(
    'USE_FAKE_BACKEND',
    defaultValue: true,
  );
}
