import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/feedback/app_avatar.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppProfileHeader extends StatelessWidget {
  const AppProfileHeader({
    super.key,
    required this.title,
    required this.initials,
    required this.name,
    required this.role,
    required this.onBack,
  });

  final String title;
  final String initials;
  final String name;
  final String role;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.viewPaddingOf(context).top;
    const radius = BorderRadius.vertical(
      bottom: Radius.circular(AppRadius.headerBottom),
    );

    return Container(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      decoration: const BoxDecoration(
        color: AppColors.headerAccent,
        borderRadius: radius,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          topInset + AppSpacing.xs,
          AppSpacing.gutter,
          AppSpacing.gutter,
        ),
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: radius,
        ),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  tooltip: AppStrings.back,
                  constraints: const BoxConstraints.tightFor(
                    width: AppSizes.backButton,
                    height: AppSizes.backButton,
                  ),
                  icon: const Icon(
                    Icons.chevron_left,
                    size: AppSizes.backButtonIcon,
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.xxs),
                Text(title, style: AppTypography.headerBarTitle),
              ],
            ),
            AppAvatar(
              initials: initials,
              background: AppColors.surface,
              foreground: AppColors.primary,
              size: AppSizes.profileAvatar,
              textStyle: AppTypography.avatarInitialsXLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(name, style: AppTypography.profileName),
            Text(role, style: AppTypography.profileRole),
          ],
        ),
      ),
    );
  }
}
