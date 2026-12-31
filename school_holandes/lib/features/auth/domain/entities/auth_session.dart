import 'package:school_holandes/features/auth/domain/entities/session_user.dart';

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.expiresAt,
    required this.requiresActivation,
    this.refreshToken,
    this.sessionId,
    this.user,
  });

  final String accessToken;
  final String? refreshToken;
  final DateTime expiresAt;
  final String? sessionId;
  final SessionUser? user;
  final bool requiresActivation;
}
