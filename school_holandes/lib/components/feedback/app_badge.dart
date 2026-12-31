import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppBadge extends StatelessWidget {
  const AppBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppSizes.badge,
        minHeight: AppSizes.badge,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.badge,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: Text('$count', style: AppTypography.badge),
    );
  }
}
