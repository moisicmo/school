import 'package:school_holandes/features/regent/domain/entities/license.dart';

class LicenseModel extends License {
  const LicenseModel({
    required super.id,
    required super.studentName,
    required super.from,
    required super.to,
    required super.reason,
  });

  factory LicenseModel.fromJson(Map<String, dynamic> json) {
    final student = json[_studentKey] as Map<String, dynamic>;

    return LicenseModel(
      id: json[_idKey] as String,
      studentName: '${student[_namesKey]} ${student[_lastNamesKey]}',
      from: DateTime.parse(json[_fromKey] as String),
      to: DateTime.parse(json[_toKey] as String),
      reason: json[_reasonKey] as String,
    );
  }

  static const _idKey = 'id';
  static const _studentKey = 'alumno';
  static const _namesKey = 'nombres';
  static const _lastNamesKey = 'apellidos';
  static const _fromKey = 'fechaDesde';
  static const _toKey = 'fechaHasta';
  static const _reasonKey = 'motivo';
}
