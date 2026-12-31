import 'package:school_holandes/features/teacher/domain/entities/license_medium.dart';

class LicenseDraft {
  const LicenseDraft({
    required this.studentCode,
    required this.from,
    required this.to,
    required this.reason,
    required this.medium,
  });

  final int studentCode;
  final DateTime from;
  final DateTime to;
  final String reason;
  final LicenseMedium medium;
}
