import 'package:school_holandes/features/teacher/domain/entities/roster_student.dart';

class AttendanceRoster {
  const AttendanceRoster({required this.students});

  final List<RosterStudent> students;
}
