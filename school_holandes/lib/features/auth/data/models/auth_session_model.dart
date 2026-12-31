import 'package:school_holandes/features/auth/data/models/session_user_model.dart';
import 'package:school_holandes/features/auth/domain/entities/auth_session.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.accessToken,
    required super.expiresAt,
    required super.requiresActivation,
    super.refreshToken,
    super.sessionId,
    super.user,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final user = json[_userKey];

    return AuthSessionModel(
      accessToken: json[_accessTokenKey] as String,
      refreshToken: json[_refreshTokenKey] as String?,
      expiresAt: DateTime.parse(json[_expiresAtKey] as String),
      sessionId: json[_sessionIdKey] as String?,
      user: user is Map<String, dynamic> ? SessionUserModel.fromJson(user) : null,
      requiresActivation: json[_requiresActivationKey] as bool,
    );
  }

  static const _accessTokenKey = 'tokenAcceso';
  static const _refreshTokenKey = 'tokenRenovacion';
  static const _expiresAtKey = 'expiraEn';
  static const _sessionIdKey = 'sesionId';
  static const _userKey = 'usuario';
  static const _requiresActivationKey = 'requiereActivacion';
}
