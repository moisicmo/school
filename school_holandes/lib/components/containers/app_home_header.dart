import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/constants/app_assets.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppHomeHeader extends StatelessWidget {
  const AppHomeHeader({
    super.key,
    required this.caption,
    required this.title,
    required this.actions,
  });

  final String caption;
  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.viewPaddingOf(context).top;

    return Container(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      decoration: const BoxDecoration(
        color: AppColors.headerAccent,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.headerBottom),
        ),
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          topInset + AppSpacing.md,
          AppSpacing.gutter,
          AppSpacing.gutter,
        ),
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.headerBottom),
          ),
        ),
        child: Row(
          children: [
            Image.asset(
              AppAssets.crest,
              height: AppSizes.headerLogo,
              semanticLabel: AppStrings.crestLabel,
            ),
            const SizedBox(width: AppSpacing.snug),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    caption,
                    style: AppTypography.greetingCaption,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    title,
                    style: AppTypography.greeting,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            for (final action in actions) ...[
              const SizedBox(width: AppSpacing.snug),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
