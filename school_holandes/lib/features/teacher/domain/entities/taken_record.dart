import 'package:school_holandes/features/teacher/domain/entities/attendance_mark.dart';

class TakenRecord {
  const TakenRecord({
    required this.id,
    required this.studentCode,
    required this.studentName,
    required this.mark,
  });

  final String id;
  final int studentCode;
  final String studentName;
  final AttendanceMark mark;
}
