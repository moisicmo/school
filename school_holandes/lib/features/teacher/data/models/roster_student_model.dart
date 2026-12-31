import 'package:school_holandes/features/teacher/domain/entities/attendance_mark.dart';
import 'package:school_holandes/features/teacher/domain/entities/roster_student.dart';

class RosterStudentModel extends RosterStudent {
  const RosterStudentModel({
    required super.code,
    required super.fullName,
    required super.mark,
    required super.hasLicense,
  });

  factory RosterStudentModel.fromJson(Map<String, dynamic> json) {
    return RosterStudentModel(
      code: json[_codeKey] as int,
      fullName: json[_nameKey] as String,
      mark: AttendanceMark.fromCode(json[_markKey] as String),
      hasLicense: json[_licenseKey] != null,
    );
  }

  static const _codeKey = 'codigo';
  static const _nameKey = 'nombreCompleto';
  static const _markKey = 'marca';
  static const _licenseKey = 'licenciaId';
}
