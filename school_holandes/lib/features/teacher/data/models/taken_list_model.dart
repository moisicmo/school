import 'package:school_holandes/features/teacher/domain/entities/attendance_mark.dart';
import 'package:school_holandes/features/teacher/domain/entities/taken_list.dart';
import 'package:school_holandes/features/teacher/domain/entities/taken_record.dart';

class TakenListModel extends TakenList {
  const TakenListModel({
    required super.id,
    required super.parallel,
    required super.subject,
    required super.registeredAt,
    required super.records,
  });

  factory TakenListModel.fromJson(Map<String, dynamic> json) {
    final records = (json[_recordsKey] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(_recordFromJson)
        .toList();

    return TakenListModel(
      id: json[_idKey] as String,
      parallel: json[_parallelKey] as String,
      subject: json[_subjectKey] as String,
      registeredAt: DateTime.parse(json[_registeredAtKey] as String).toLocal(),
      records: records,
    );
  }

  static TakenRecord _recordFromJson(Map<String, dynamic> json) {
    final student = json[_studentKey] as Map<String, dynamic>;
    return TakenRecord(
      id: json[_idKey] as String,
      studentCode: student[_codeKey] as int,
      studentName: '${student[_lastNamesKey]} ${student[_namesKey]}',
      mark: AttendanceMark.fromCode(json[_markKey] as String),
    );
  }

  static const _idKey = 'id';
  static const _parallelKey = 'paralelo';
  static const _subjectKey = 'materia';
  static const _registeredAtKey = 'registradaEn';
  static const _recordsKey = 'registros';
  static const _studentKey = 'alumno';
  static const _codeKey = 'codigo';
  static const _namesKey = 'nombres';
  static const _lastNamesKey = 'apellidos';
  static const _markKey = 'marca';
}
