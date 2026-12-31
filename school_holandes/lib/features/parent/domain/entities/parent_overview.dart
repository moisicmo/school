import 'package:school_holandes/features/parent/domain/entities/student.dart';
import 'package:school_holandes/features/parent/domain/entities/unread_counts.dart';

class ParentOverview {
  const ParentOverview({
    required this.guardianFullName,
    required this.students,
    required this.unread,
    this.guardianEmail,
    this.guardianPhone,
  });

  final String guardianFullName;
  final String? guardianEmail;
  final String? guardianPhone;
  final List<Student> students;
  final UnreadCounts unread;

  String get guardianFirstName => guardianFullName.split(' ').first;

  String get guardianInitials {
    final parts = guardianFullName.trim().split(RegExp(r'\s+'));
    final first = parts.first.isEmpty ? '' : parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return '$first$last'.toUpperCase();
  }
}
