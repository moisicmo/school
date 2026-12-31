import 'package:school_holandes/features/interviews/domain/entities/interview.dart';
import 'package:school_holandes/features/interviews/domain/entities/interview_status.dart';

class InterviewModel extends Interview {
  const InterviewModel({
    required super.id,
    required super.teacher,
    required super.studentCode,
    required super.studentFirstName,
    required super.status,
    required super.reason,
    super.scheduledAt,
    super.place,
  });

  factory InterviewModel.fromJson(Map<String, dynamic> json) {
    final student = json[_studentKey] as Map<String, dynamic>;
    return InterviewModel(
      id: json[_idKey] as String,
      teacher: json[_teacherKey] as String,
      studentCode: (student[_codeKey] as num).toInt(),
      studentFirstName: student[_firstNameKey] as String,
      status: _statuses[json[_statusKey]] ?? InterviewStatus.requested,
      reason: json[_reasonKey] as String? ?? '',
      scheduledAt: _parseSchedule(
        json[_dateKey] as String?,
        json[_timeKey] as String?,
      ),
      place: json[_placeKey] as String?,
    );
  }

  static DateTime? _parseSchedule(String? date, String? time) {
    if (date == null) return null;
    return DateTime.parse('$date$_separator${time ?? _defaultTime}');
  }

  static const _separator = 'T';
  static const _defaultTime = '00:00';

  static const _idKey = 'id';
  static const _teacherKey = 'profesor';
  static const _studentKey = 'alumno';
  static const _codeKey = 'codigo';
  static const _firstNameKey = 'nombres';
  static const _statusKey = 'estado';
  static const _reasonKey = 'motivo';
  static const _dateKey = 'fecha';
  static const _timeKey = 'hora';
  static const _placeKey = 'lugar';

  static const _statuses = {
    'SOLICITADA': InterviewStatus.requested,
    'PROPUESTA': InterviewStatus.proposed,
    'REPROGRAMACION_PEDIDA': InterviewStatus.rescheduleRequested,
    'CONFIRMADA': InterviewStatus.confirmed,
    'RECHAZADA': InterviewStatus.rejected,
  };
}
