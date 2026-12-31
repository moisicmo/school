import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/feedback/app_icon_circle.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_incident.dart';
import 'package:school_holandes/features/parent/presentation/mappers/attendance_status_style.dart';

class IncidentCard extends StatelessWidget {
  const IncidentCard({super.key, required this.incident});

  final NoticeIncident incident;

  @override
  Widget build(BuildContext context) {
    final status = incident.status;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconCircle(
                icon: status.icon,
                background: status.background,
                foreground: status.foreground,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.incidentTitle(status.label, incident.subject),
                      style: AppTypography.incidentTitle,
                    ),
                    Text(
                      AppStrings.classBlock(
                        incident.blockStart,
                        incident.blockEnd,
                      ),
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: AppSpacing.snug),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.cardBorder,
                  width: AppSizes.divider,
                ),
              ),
            ),
            child: Text.rich(
              TextSpan(
                style: AppTypography.noticeMessage,
                children: [
                  const TextSpan(text: AppStrings.registeredByPrefix),
                  TextSpan(
                    text: incident.registeredBy,
                    style: AppTypography.noticeMessageBold,
                  ),
                  const TextSpan(text: AppStrings.registeredAtInfix),
                  TextSpan(text: DateFormatter.time(incident.registeredAt)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
