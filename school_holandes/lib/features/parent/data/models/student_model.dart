import 'package:school_holandes/features/parent/domain/entities/student.dart';

class StudentModel extends Student {
  const StudentModel({
    required super.code,
    required super.firstName,
    required super.lastName,
    required super.grade,
    required super.unreadNotices,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      code: json[_codeKey] as int,
      firstName: json[_firstNameKey] as String,
      lastName: json[_lastNameKey] as String,
      grade: json[_gradeKey] as String? ?? '',
      unreadNotices: json[_unreadNoticesKey] as int? ?? 0,
    );
  }

  static const _codeKey = 'codigo';
  static const _firstNameKey = 'nombres';
  static const _lastNameKey = 'apellidos';
  static const _gradeKey = 'paralelo';
  static const _unreadNoticesKey = 'avisosNoLeidos';
}
