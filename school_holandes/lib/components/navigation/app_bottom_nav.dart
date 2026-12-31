import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/feedback/app_badge.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_shadows.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final int badgeCount;
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.cozy,
          AppSpacing.tight,
          AppSpacing.cozy,
          AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.nav),
          boxShadow: AppShadows.floating,
        ),
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.nav),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: _NavButton(
                    item: items[index],
                    selected: index == selectedIndex,
                    onTap: () => onSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.navHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: AppSizes.navPillWidth,
                  height: AppSizes.navPillHeight,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.secondary : null,
                    borderRadius: BorderRadius.circular(AppRadius.navPill),
                  ),
                  child: Icon(
                    item.icon,
                    size: AppSizes.navIcon,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
                if (item.badgeCount > 0)
                  Positioned(
                    top: -AppSpacing.xxs,
                    right: AppSpacing.snug,
                    child: AppBadge(count: item.badgeCount),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.hairline),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppSizes.navMaxTextScale,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  style: selected
                      ? AppTypography.navLabelSelected
                      : AppTypography.navLabel,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
