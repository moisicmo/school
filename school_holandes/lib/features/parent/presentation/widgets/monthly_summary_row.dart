import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_stat_tile.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/features/parent/domain/entities/monthly_summary.dart';

class MonthlySummaryRow extends StatelessWidget {
  const MonthlySummaryRow({super.key, required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: AppStatTile(
              value: summary.absences,
              label: AppStrings.absences(summary.absences),
              background: AppColors.errorContainer,
              foreground: AppColors.onErrorContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.snug),
          Expanded(
            child: AppStatTile(
              value: summary.delays,
              label: AppStrings.delays(summary.delays),
              background: AppColors.warningContainer,
              foreground: AppColors.onWarningContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.snug),
          Expanded(
            child: AppStatTile(
              value: summary.pendingTasks,
              label: AppStrings.pendingTasks(summary.pendingTasks),
              background: AppColors.accentContainer,
              foreground: AppColors.onAccentContainer,
            ),
          ),
        ],
      ),
    );
  }
}
