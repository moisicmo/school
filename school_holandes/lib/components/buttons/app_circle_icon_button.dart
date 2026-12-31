import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/feedback/app_badge.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';

class AppCircleIconButton extends StatelessWidget {
  const AppCircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: AppColors.surface,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox(
                width: AppSizes.circleButton,
                height: AppSizes.circleButton,
                child: Icon(
                  icon,
                  size: AppSizes.circleButtonIcon,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          if (badgeCount > 0)
            Positioned(
              top: -AppSpacing.hairline,
              right: -AppSpacing.hairline,
              child: AppBadge(count: badgeCount),
            ),
        ],
      ),
    );
  }
}
