import 'package:school_holandes/features/auth/domain/entities/user_role.dart';

class SessionUser {
  const SessionUser({
    required this.id,
    required this.fullName,
    required this.roles,
  });

  final String id;
  final String fullName;
  final List<UserRole> roles;
}
