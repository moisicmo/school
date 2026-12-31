import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/features/parent/domain/entities/attendance_status.dart';

extension AttendanceStatusStyle on AttendanceStatus {
  String get label {
    switch (this) {
      case AttendanceStatus.present:
        return AppStrings.statusPresent;
      case AttendanceStatus.absent:
        return AppStrings.statusAbsent;
      case AttendanceStatus.late:
        return AppStrings.statusLate;
    }
  }

  IconData get icon {
    switch (this) {
      case AttendanceStatus.present:
        return Icons.check;
      case AttendanceStatus.absent:
        return Icons.cancel_outlined;
      case AttendanceStatus.late:
        return Icons.schedule;
    }
  }

  Color get background {
    switch (this) {
      case AttendanceStatus.present:
        return AppColors.successContainer;
      case AttendanceStatus.absent:
        return AppColors.errorContainer;
      case AttendanceStatus.late:
        return AppColors.warningContainer;
    }
  }

  Color get foreground {
    switch (this) {
      case AttendanceStatus.present:
        return AppColors.onSuccessContainer;
      case AttendanceStatus.absent:
        return AppColors.onErrorContainer;
      case AttendanceStatus.late:
        return AppColors.onWarningContainer;
    }
  }
}
