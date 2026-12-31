import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/constants/app_assets.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.viewPaddingOf(context).top;

    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        topInset + AppSpacing.xxl,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            AppAssets.crest,
            height: AppSizes.logo,
            semanticLabel: AppStrings.crestLabel,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: AppTypography.headerTitle),
          Text(subtitle, style: AppTypography.headerSubtitle),
        ],
      ),
    );
  }
}
