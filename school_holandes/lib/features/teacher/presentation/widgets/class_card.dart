import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/feedback/app_status_chip.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';

class ClassCard extends StatelessWidget {
  const ClassCard({super.key, required this.slot, required this.onTap});

  final ClassSlot slot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: MediaQuery.textScalerOf(
                context,
              ).scale(AppSizes.classTimeColumn),
            ),
            child: Text(slot.startTime, style: AppTypography.cardTitle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(slot.subject, style: AppTypography.listTitle),
                    Text(slot.parallel, style: AppTypography.caption),
                  ],
                ),
                _buildStatus(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatus() {
    if (slot.isTaken) {
      return const AppStatusChip(
        label: AppStrings.classTaken,
        icon: Icons.check,
        background: AppColors.successContainer,
        foreground: AppColors.onSuccessContainer,
      );
    }
    return const AppStatusChip(
      label: AppStrings.classPending,
      icon: Icons.schedule,
      background: AppColors.warningContainer,
      foreground: AppColors.onWarningContainer,
    );
  }
}
