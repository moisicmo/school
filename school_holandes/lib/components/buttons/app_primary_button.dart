import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(AppSizes.button),
        shape: const StadiumBorder(),
        backgroundColor: AppColors.primary,
        disabledBackgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        disabledForegroundColor: AppColors.onPrimary,
        textStyle: AppTypography.button,
      ),
      child: isLoading
          ? const SizedBox(
              width: AppSizes.loader,
              height: AppSizes.loader,
              child: CircularProgressIndicator(
                strokeWidth: AppSizes.loaderStroke,
                color: AppColors.onPrimary,
              ),
            )
          : Text(label),
    );
  }
}
