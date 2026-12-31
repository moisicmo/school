import 'package:school_holandes/features/interviews/domain/entities/interview_status.dart';

class Interview {
  const Interview({
    required this.id,
    required this.teacher,
    required this.studentCode,
    required this.studentFirstName,
    required this.status,
    required this.reason,
    this.scheduledAt,
    this.place,
  });

  final String id;
  final String teacher;
  final int studentCode;
  final String studentFirstName;
  final InterviewStatus status;
  final String reason;
  final DateTime? scheduledAt;
  final String? place;

  bool get needsResponse => status == InterviewStatus.proposed;

  bool isPast(DateTime now) {
    final date = scheduledAt;
    return status == InterviewStatus.rejected ||
        (status == InterviewStatus.confirmed &&
            date != null &&
            date.isBefore(now));
  }

  String get teacherInitials {
    final parts = teacher.trim().split(RegExp(r'\s+'));
    final first = parts.first.isEmpty ? '' : parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return '$first$last'.toUpperCase();
  }
}
