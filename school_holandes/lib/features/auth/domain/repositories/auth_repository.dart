import 'package:school_holandes/features/auth/domain/entities/auth_session.dart';

abstract class AuthRepository {
  Future<AuthSession> login({
    required String username,
    required String password,
    String? closeSessionId,
  });

  Future<AuthSession> activateAccount({
    required String activationToken,
    required String email,
    required String phone,
    required String newPassword,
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

  Future<bool> hasSession();

  Future<bool> isTeacherSession();

  Future<bool> isRegentSession();
}
