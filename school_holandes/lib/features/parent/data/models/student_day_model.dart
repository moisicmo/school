import 'package:school_holandes/features/parent/domain/entities/attendance_status.dart';
import 'package:school_holandes/features/parent/domain/entities/class_session.dart';
import 'package:school_holandes/features/parent/domain/entities/monthly_summary.dart';
import 'package:school_holandes/features/parent/domain/entities/student_day.dart';

class StudentDayModel extends StudentDay {
  const StudentDayModel({
    required super.date,
    required super.classes,
    required super.summary,
  });

  factory StudentDayModel.fromJson(Map<String, dynamic> json) {
    final classes = json[_classesKey] as List<dynamic>;
    final summary = json[_summaryKey] as Map<String, dynamic>;

    return StudentDayModel(
      date: DateTime.parse(json[_dateKey] as String),
      classes: [
        for (final item in classes.cast<Map<String, dynamic>>())
          ClassSession(
            time: item[_timeKey] as String,
            subject: item[_subjectKey] as String,
            status: statusFromMark(item[_markKey] as String),
          ),
      ],
      summary: MonthlySummary(
        absences: summary[_absencesKey] as int,
        delays: summary[_delaysKey] as int,
        pendingTasks: summary[_pendingTasksKey] as int,
      ),
    );
  }

  static AttendanceStatus statusFromMark(String mark) {
    return _statuses[mark] ?? AttendanceStatus.present;
  }

  static const _dateKey = 'fecha';
  static const _classesKey = 'clases';
  static const _summaryKey = 'resumenMes';
  static const _timeKey = 'hora';
  static const _subjectKey = 'materia';
  static const _markKey = 'marca';
  static const _absencesKey = 'faltas';
  static const _delaysKey = 'atrasos';
  static const _pendingTasksKey = 'tareasPendientes';

  static const _statuses = {
    'P': AttendanceStatus.present,
    'F': AttendanceStatus.absent,
    'A': AttendanceStatus.late,
  };
}
