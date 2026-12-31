import 'package:school_holandes/features/teacher/domain/entities/teacher_assignment.dart';

class TeacherProfile {
  const TeacherProfile({
    required this.fullName,
    required this.email,
    required this.assignments,
  });

  final String fullName;
  final String? email;
  final List<TeacherAssignment> assignments;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;
}
