import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppBackBar extends StatelessWidget {
  const AppBackBar({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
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
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.xxs),
        Expanded(child: Text(title, style: AppTypography.cardTitle)),
      ],
    );
  }
}
