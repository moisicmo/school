import 'package:school_holandes/features/teacher/domain/entities/attendance_mark.dart';

class AttendanceSubmission {
  const AttendanceSubmission({
    required this.id,
    required this.scheduleId,
    required this.date,
    required this.takenAt,
    required this.marks,
  });

  final String id;
  final String scheduleId;
  final DateTime date;
  final DateTime takenAt;
  final Map<int, AttendanceMark> marks;
}
