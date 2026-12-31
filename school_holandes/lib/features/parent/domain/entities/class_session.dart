import 'package:school_holandes/features/parent/domain/entities/attendance_status.dart';

class ClassSession {
  const ClassSession({
    required this.time,
    required this.subject,
    required this.status,
  });

  final String time;
  final String subject;
  final AttendanceStatus status;
}
