import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_mark.dart';

class AttendanceMarkStyle {
  const AttendanceMarkStyle._();

  static String label(AttendanceMark mark) {
    switch (mark) {
      case AttendanceMark.present:
        return AppStrings.markPresent;
      case AttendanceMark.absent:
        return AppStrings.markAbsent;
      case AttendanceMark.late:
        return AppStrings.markLate;
      case AttendanceMark.license:
        return AppStrings.markLicense;
    }
  }

  static IconData icon(AttendanceMark mark) {
    switch (mark) {
      case AttendanceMark.present:
        return Icons.check_circle_outline;
      case AttendanceMark.absent:
        return Icons.cancel_outlined;
      case AttendanceMark.late:
        return Icons.schedule;
      case AttendanceMark.license:
        return Icons.description_outlined;
    }
  }

  static Color background(AttendanceMark mark) {
    switch (mark) {
      case AttendanceMark.present:
        return AppColors.successContainer;
      case AttendanceMark.absent:
        return AppColors.errorContainer;
      case AttendanceMark.late:
        return AppColors.warningContainer;
      case AttendanceMark.license:
        return AppColors.infoContainer;
    }
  }

  static Color foreground(AttendanceMark mark) {
    switch (mark) {
      case AttendanceMark.present:
        return AppColors.onSuccessContainer;
      case AttendanceMark.absent:
        return AppColors.onErrorContainer;
      case AttendanceMark.late:
        return AppColors.onWarningContainer;
      case AttendanceMark.license:
        return AppColors.onInfoContainer;
    }
  }
}
