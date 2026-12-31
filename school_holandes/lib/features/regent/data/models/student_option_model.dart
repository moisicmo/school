import 'package:school_holandes/features/regent/domain/entities/student_option.dart';

class StudentOptionModel extends StudentOption {
  const StudentOptionModel({
    required super.code,
    required super.fullName,
    required super.parallel,
  });

  factory StudentOptionModel.fromJson(Map<String, dynamic> json) {
    final enrollment = json[_enrollmentKey] as Map<String, dynamic>?;

    return StudentOptionModel(
      code: json[_codeKey] as int,
      fullName: '${json[_namesKey]} ${json[_lastNamesKey]}',
      parallel: enrollment?[_parallelKey] as String?,
    );
  }

  static const _codeKey = 'codigo';
  static const _namesKey = 'nombres';
  static const _lastNamesKey = 'apellidos';
  static const _enrollmentKey = 'matriculaActual';
  static const _parallelKey = 'paralelo';
}
