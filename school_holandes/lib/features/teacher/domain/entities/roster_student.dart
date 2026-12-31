import 'package:school_holandes/features/teacher/domain/entities/attendance_mark.dart';

class RosterStudent {
  const RosterStudent({
    required this.code,
    required this.fullName,
    required this.mark,
    required this.hasLicense,
  });

  final int code;
  final String fullName;
  final AttendanceMark mark;
  final bool hasLicense;
}
