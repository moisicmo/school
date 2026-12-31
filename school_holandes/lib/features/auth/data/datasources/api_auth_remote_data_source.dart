import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/device/device_info.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:school_holandes/features/auth/data/models/activation_request_model.dart';
import 'package:school_holandes/features/auth/data/models/auth_session_model.dart';
import 'package:school_holandes/features/auth/data/models/login_request_model.dart';

class ApiAuthRemoteDataSource implements AuthRemoteDataSource {
  const ApiAuthRemoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<AuthSessionModel> login({
    required String username,
    required String password,
    required DeviceInfo device,
    String? closeSessionId,
  }) async {
    final request = LoginRequestModel(
      username: username,
      password: password,
      device: device,
      closeSessionId: closeSessionId,
    );
    final json = await _client.post(
      ApiConstants.loginEndpoint,
      body: request.toJson(),
    );
    return AuthSessionModel.fromJson(json);
  }

  @override
  Future<AuthSessionModel> activateAccount({
    required String activationToken,
    required String email,
    required String phone,
    required String newPassword,
    required DeviceInfo device,
  }) async {
    final request = ActivationRequestModel(
      email: email,
      phone: phone,
      newPassword: newPassword,
      device: device,
    );
    final json = await _client.post(
      ApiConstants.activationEndpoint,
      body: request.toJson(),
      headers: {
        ApiConstants.authorizationHeader:
            '${ApiConstants.bearerPrefix}$activationToken',
      },
    );
    return AuthSessionModel.fromJson(json);
  }

  @override
  Future<void> logout() async {
    await _client.post(ApiConstants.logoutEndpoint);
  }

  @override
  Future<void> requestPasswordRecovery(String email) async {
    await _client.post(ApiConstants.recoveryEndpoint, body: {_emailKey: email});
  }

  @override
  Future<void> confirmPasswordRecovery({
    required String token,
    required String newPassword,
  }) async {
    await _client.post(
      ApiConstants.recoveryConfirmEndpoint,
      body: {_tokenKey: token, _newKey: newPassword},
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.put(
      ApiConstants.passwordEndpoint,
      body: {_currentKey: currentPassword, _newKey: newPassword},
    );
  }

  static const _emailKey = 'correo';
  static const _tokenKey = 'token';
  static const _currentKey = 'claveActual';
  static const _newKey = 'claveNueva';
}
