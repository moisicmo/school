import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/device/device_info.dart';
import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:school_holandes/features/auth/data/datasources/fake_auth_data.dart';
import 'package:school_holandes/features/auth/data/models/auth_session_model.dart';

class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  const FakeAuthRemoteDataSource();

  @override
  Future<AuthSessionModel> login({
    required String username,
    required String password,
    required DeviceInfo device,
    String? closeSessionId,
  }) async {
    await Future<void>.delayed(FakeAuthData.latency);
    if (username == FakeAuthData.pendingUsername &&
        password == FakeAuthData.pendingPassword) {
      return AuthSessionModel.fromJson(
        FakeAuthData.activationPendingResponse(DateTime.now()),
      );
    }
    if (username == FakeAuthData.limitedUsername &&
        password == FakeAuthData.password) {
      if (closeSessionId == null) {
        throw ApiException(
          type: ApiErrorType.conflict,
          code: ApiErrorCodes.deviceLimit,
          details: FakeAuthData.deviceLimitProblem(DateTime.now()),
        );
      }
      return AuthSessionModel.fromJson(
        FakeAuthData.loginResponse(DateTime.now()),
      );
    }
    if (username == FakeAuthData.teacherUsername &&
        password == FakeAuthData.password) {
      return AuthSessionModel.fromJson(
        FakeAuthData.teacherLoginResponse(DateTime.now()),
      );
    }
    if (username == FakeAuthData.regentUsername &&
        password == FakeAuthData.password) {
      return AuthSessionModel.fromJson(
        FakeAuthData.regentLoginResponse(DateTime.now()),
      );
    }
    final isValid =
        username == FakeAuthData.username && password == FakeAuthData.password;
    if (!isValid) {
      throw const ApiException(
        type: ApiErrorType.unauthorized,
        code: ApiErrorCodes.invalidCredentials,
      );
    }
    return AuthSessionModel.fromJson(FakeAuthData.loginResponse(DateTime.now()));
  }

  @override
  Future<AuthSessionModel> activateAccount({
    required String activationToken,
    required String email,
    required String phone,
    required String newPassword,
    required DeviceInfo device,
  }) async {
    await Future<void>.delayed(FakeAuthData.latency);
    if (activationToken != FakeAuthData.activationToken) {
      throw const ApiException(
        type: ApiErrorType.unauthorized,
        statusCode: ApiConstants.unauthorizedStatus,
      );
    }
    return AuthSessionModel.fromJson(FakeAuthData.loginResponse(DateTime.now()));
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(FakeAuthData.latency);
  }

  @override
  Future<void> requestPasswordRecovery(String email) async {
    await Future<void>.delayed(FakeAuthData.latency);
  }

  @override
  Future<void> confirmPasswordRecovery({
    required String token,
    required String newPassword,
  }) async {
    await Future<void>.delayed(FakeAuthData.latency);
    if (token != FakeAuthData.resetToken) {
      throw const ApiException(
        type: ApiErrorType.server,
        code: ApiErrorCodes.invalidResetToken,
      );
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(FakeAuthData.latency);
    if (currentPassword != FakeAuthData.password) {
      throw const ApiException(
        type: ApiErrorType.unknown,
        code: ApiErrorCodes.wrongCurrentPassword,
      );
    }
    if (newPassword == currentPassword) {
      throw const ApiException(
        type: ApiErrorType.unknown,
        code: ApiErrorCodes.repeatedPassword,
      );
    }
  }
}
