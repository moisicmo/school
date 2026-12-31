import 'package:school_holandes/core/constants/storage_keys.dart';
import 'package:school_holandes/core/device/device_info.dart';
import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/storage/flags_storage.dart';
import 'package:school_holandes/core/storage/token_storage.dart';
import 'package:school_holandes/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:school_holandes/features/auth/data/models/open_session_model.dart';
import 'package:school_holandes/features/auth/domain/entities/auth_session.dart';
import 'package:school_holandes/features/auth/domain/entities/device_limit_exception.dart';
import 'package:school_holandes/features/auth/domain/entities/user_role.dart';
import 'package:school_holandes/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this._remoteDataSource,
    required this._tokenStorage,
    required this._flagsStorage,
    required this._deviceInfoProvider,
  });

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;
  final FlagsStorage _flagsStorage;
  final DeviceInfoProvider _deviceInfoProvider;

  static const _openSessionsKey = 'sesionesAbiertas';

  @override
  Future<AuthSession> login({
    required String username,
    required String password,
    String? closeSessionId,
  }) async {
    final AuthSession session;
    try {
      session = await _remoteDataSource.login(
        username: username,
        password: password,
        device: _deviceInfoProvider.read(),
        closeSessionId: closeSessionId,
      );
    } on ApiException catch (error) {
      if (error.code != ApiErrorCodes.deviceLimit) rethrow;
      throw _deviceLimit(error);
    }
    if (!session.requiresActivation) {
      await _saveSession(session);
    }
    return session;
  }

  @override
  Future<AuthSession> activateAccount({
    required String activationToken,
    required String email,
    required String phone,
    required String newPassword,
  }) async {
    final session = await _remoteDataSource.activateAccount(
      activationToken: activationToken,
      email: email,
      phone: phone,
      newPassword: newPassword,
      device: _deviceInfoProvider.read(),
    );
    await _saveSession(session);
    return session;
  }

  @override
  Future<void> logout() async {
    await _remoteDataSource.logout().catchError((Object _) {});
    await _tokenStorage.clear();
    await _flagsStorage.write(StorageKeys.teacherSession, value: false);
    await _flagsStorage.write(StorageKeys.regentSession, value: false);
  }

  @override
  Future<void> requestPasswordRecovery(String email) {
    return _remoteDataSource.requestPasswordRecovery(email);
  }

  @override
  Future<void> confirmPasswordRecovery({
    required String token,
    required String newPassword,
  }) {
    return _remoteDataSource.confirmPasswordRecovery(
      token: token,
      newPassword: newPassword,
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _remoteDataSource.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  @override
  Future<bool> hasSession() async {
    final token = await _tokenStorage.readAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<bool> isTeacherSession() {
    return _flagsStorage.read(StorageKeys.teacherSession);
  }

  @override
  Future<bool> isRegentSession() {
    return _flagsStorage.read(StorageKeys.regentSession);
  }

  DeviceLimitException _deviceLimit(ApiException error) {
    final sessions = error.details?[_openSessionsKey] as List<dynamic>?;
    return DeviceLimitException([
      for (final item in (sessions ?? const []).cast<Map<String, dynamic>>())
        OpenSessionModel.fromJson(item),
    ]);
  }

  Future<void> _saveSession(AuthSession session) async {
    await _tokenStorage.save(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );
    final isTeacher = session.user?.roles.contains(UserRole.teacher) ?? false;
    await _flagsStorage.write(StorageKeys.teacherSession, value: isTeacher);
    final isRegent = session.user?.roles.contains(UserRole.regent) ?? false;
    await _flagsStorage.write(StorageKeys.regentSession, value: isRegent);
  }
}
