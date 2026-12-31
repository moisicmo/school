import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppRequirementRow extends StatelessWidget {
  const AppRequirementRow({super.key, required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final color = met ? AppColors.onSuccessContainer : AppColors.textSecondary;

    return Row(
      children: [
        Icon(
          met ? Icons.check : Icons.circle_outlined,
          size: AppSizes.requirementIcon,
          color: color,
        ),
        const SizedBox(width: AppSpacing.snug),
        Expanded(
          child: Text(label, style: AppTypography.body.copyWith(color: color)),
        ),
      ],
    );
  }
}
