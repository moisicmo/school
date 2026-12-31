import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/feedback/app_status_chip.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/parent/domain/entities/class_session.dart';
import 'package:school_holandes/features/parent/presentation/mappers/attendance_status_style.dart';

class TodayClassesCard extends StatelessWidget {
  const TodayClassesCard({super.key, required this.date, required this.classes});

  final DateTime date;
  final List<ClassSession> classes;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.cozy,
        AppSpacing.cozy,
        AppSpacing.cozy,
        AppSpacing.tight,
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  AppStrings.todayInClasses,
                  style: AppTypography.cardTitle,
                ),
              ),
              Text(DateFormatter.shortDate(date), style: AppTypography.caption),
            ],
          ),
          if (classes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(AppStrings.noClassesToday, style: AppTypography.body),
            ),
          for (var index = 0; index < classes.length; index++)
            _ClassSessionTile(
              session: classes[index],
              showDivider: index < classes.length - 1,
            ),
        ],
      ),
    );
  }
}

class _ClassSessionTile extends StatelessWidget {
  const _ClassSessionTile({required this.session, required this.showDivider});

  final ClassSession session;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final status = session.status;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.tight + AppSpacing.hairline),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(
                  color: AppColors.cardBorder,
                  width: AppSizes.divider,
                ),
              )
            : null,
      ),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: MediaQuery.textScalerOf(
                context,
              ).scale(AppSizes.timeColumn),
            ),
            child: Text(session.time, style: AppTypography.rowCaption),
          ),
          const SizedBox(width: AppSpacing.snug),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                Text(session.subject, style: AppTypography.rowTitle),
                AppStatusChip(
                  label: status.label,
                  icon: status.icon,
                  background: status.background,
                  foreground: status.foreground,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
