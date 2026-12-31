import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';

class AppFeatureIcon extends StatelessWidget {
  const AppFeatureIcon({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.featureIconTile,
      height: AppSizes.featureIconTile,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(AppRadius.featureIcon),
      ),
      child: Icon(
        icon,
        size: AppSizes.featureIcon,
        color: AppColors.primary,
      ),
    );
  }
}
