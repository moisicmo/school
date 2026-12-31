import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/features/notices/domain/entities/incident_type.dart';
import 'package:school_holandes/features/notices/domain/entities/notice.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_category.dart';

enum NoticeAppearance { absence, delay, missingTask, correction, info }

extension NoticePresentation on Notice {
  NoticeAppearance get appearance {
    if (category == NoticeCategory.correction) {
      return NoticeAppearance.correction;
    }
    switch (incidentType) {
      case IncidentType.absence:
      case IncidentType.missingDay:
        return NoticeAppearance.absence;
      case IncidentType.delay:
        return NoticeAppearance.delay;
      case IncidentType.missingTask:
        return NoticeAppearance.missingTask;
      default:
        return NoticeAppearance.info;
    }
  }

  String get tagLabel {
    if (category == NoticeCategory.correction) return AppStrings.tagCorrection;

    final type = incidentType;
    if (type != null) return type.label;

    switch (category) {
      case NoticeCategory.communication:
        return AppStrings.tagCommunication;
      case NoticeCategory.interview:
        return AppStrings.tagInterview;
      case NoticeCategory.observation:
        return AppStrings.tagObservation;
      case NoticeCategory.incident:
      case NoticeCategory.correction:
        return AppStrings.tagNotice;
    }
  }
}

extension IncidentTypeLabel on IncidentType {
  String get label {
    switch (this) {
      case IncidentType.absence:
        return AppStrings.tagAbsence;
      case IncidentType.delay:
        return AppStrings.tagDelay;
      case IncidentType.license:
        return AppStrings.tagLicense;
      case IncidentType.missingDay:
        return AppStrings.tagMissingDay;
      case IncidentType.missingTask:
        return AppStrings.tagMissingTask;
      case IncidentType.reprimand:
        return AppStrings.tagReprimand;
      case IncidentType.congratulation:
        return AppStrings.tagCongratulation;
      case IncidentType.present:
        return AppStrings.tagPresent;
    }
  }
}

extension NoticeAppearanceStyle on NoticeAppearance {
  IconData get icon {
    switch (this) {
      case NoticeAppearance.absence:
        return Icons.cancel_outlined;
      case NoticeAppearance.delay:
        return Icons.schedule;
      case NoticeAppearance.missingTask:
        return Icons.edit_outlined;
      case NoticeAppearance.correction:
        return Icons.reply;
      case NoticeAppearance.info:
        return Icons.info_outline;
    }
  }

  Color get background {
    switch (this) {
      case NoticeAppearance.absence:
        return AppColors.errorContainer;
      case NoticeAppearance.delay:
        return AppColors.warningContainer;
      case NoticeAppearance.missingTask:
        return AppColors.accentContainer;
      case NoticeAppearance.correction:
        return AppColors.neutralContainer;
      case NoticeAppearance.info:
        return AppColors.secondary;
    }
  }

  Color get foreground {
    switch (this) {
      case NoticeAppearance.absence:
        return AppColors.onErrorContainer;
      case NoticeAppearance.delay:
        return AppColors.onWarningContainer;
      case NoticeAppearance.missingTask:
        return AppColors.onAccentContainer;
      case NoticeAppearance.correction:
        return AppColors.onNeutralContainer;
      case NoticeAppearance.info:
        return AppColors.onSecondary;
    }
  }
}
