import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppInfoBanner extends StatelessWidget {
  const AppInfoBanner({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      child: Row(
        children: [
          Icon(icon, size: AppSizes.bannerIcon, color: AppColors.onSecondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(message, style: AppTypography.banner)),
        ],
      ),
    );
  }
}
