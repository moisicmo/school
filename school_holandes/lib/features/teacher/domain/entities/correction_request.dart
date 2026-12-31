import 'package:school_holandes/features/teacher/domain/entities/attendance_mark.dart';
import 'package:school_holandes/features/teacher/domain/entities/license_medium.dart';

class CorrectionRequest {
  const CorrectionRequest({
    required this.recordId,
    required this.newMark,
    required this.reason,
    this.licenseMedium,
  });

  final String recordId;
  final AttendanceMark newMark;
  final String reason;
  final LicenseMedium? licenseMedium;
}
