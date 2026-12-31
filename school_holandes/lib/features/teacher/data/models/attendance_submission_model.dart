import 'package:school_holandes/core/utils/api_date.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_submission.dart';

class AttendanceSubmissionModel {
  const AttendanceSubmissionModel._();

  static Map<String, dynamic> toJson(AttendanceSubmission submission) {
    return {
      _idKey: submission.id,
      _typeKey: _subjectType,
      _scheduleKey: submission.scheduleId,
      _dateKey: ApiDate.format(submission.date),
      _originKey: _onlineOrigin,
      _takenAtKey: submission.takenAt.toUtc().toIso8601String(),
      _recordsKey: [
        for (final entry in submission.marks.entries)
          {_studentKey: entry.key, _markKey: entry.value.code},
      ],
    };
  }

  static const _idKey = 'id';
  static const _typeKey = 'tipo';
  static const _scheduleKey = 'horarioClaseId';
  static const _dateKey = 'fecha';
  static const _originKey = 'origen';
  static const _takenAtKey = 'tomadaEn';
  static const _recordsKey = 'registros';
  static const _studentKey = 'alumnoId';
  static const _markKey = 'marca';
  static const _subjectType = 'MATERIA';
  static const _onlineOrigin = 'EN_LINEA';
}
