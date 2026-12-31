import 'package:school_holandes/core/device/device_info.dart';
import 'package:school_holandes/features/auth/data/models/auth_session_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSessionModel> login({
    required String username,
    required String password,
    required DeviceInfo device,
    String? closeSessionId,
  });

  Future<AuthSessionModel> activateAccount({
    required String activationToken,
    required String email,
    required String phone,
    required String newPassword,
    required DeviceInfo device,
  });

  Future<void> logout();

  Future<void> requestPasswordRecovery(String email);

  Future<void> confirmPasswordRecovery({
    required String token,
    required String newPassword,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
