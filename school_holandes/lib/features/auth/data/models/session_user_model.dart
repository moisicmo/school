import 'package:school_holandes/features/auth/domain/entities/session_user.dart';
import 'package:school_holandes/features/auth/domain/entities/user_role.dart';

class SessionUserModel extends SessionUser {
  const SessionUserModel({
    required super.id,
    required super.fullName,
    required super.roles,
  });

  factory SessionUserModel.fromJson(Map<String, dynamic> json) {
    final roles = (json[_rolesKey] as List<dynamic>)
        .map((role) => _rolesByCode[role])
        .whereType<UserRole>()
        .toList();

    return SessionUserModel(
      id: json[_idKey] as String,
      fullName: json[_fullNameKey] as String,
      roles: roles,
    );
  }

  static const _idKey = 'id';
  static const _fullNameKey = 'nombreCompleto';
  static const _rolesKey = 'roles';

  static const _rolesByCode = {
    'PADRE': UserRole.parent,
    'PROFESOR': UserRole.teacher,
    'REGENTE': UserRole.regent,
    'ADMINISTRATIVO': UserRole.administrative,
    'DIRECCION': UserRole.director,
  };
}
