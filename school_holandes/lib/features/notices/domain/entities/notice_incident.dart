import 'package:school_holandes/features/parent/domain/entities/attendance_status.dart';

class NoticeIncident {
  const NoticeIncident({
    required this.status,
    required this.subject,
    required this.blockStart,
    required this.blockEnd,
    required this.registeredBy,
    required this.registeredAt,
  });

  final AttendanceStatus status;
  final String subject;
  final String blockStart;
  final String blockEnd;
  final String registeredBy;
  final DateTime registeredAt;
}
