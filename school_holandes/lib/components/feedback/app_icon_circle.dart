import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';

class AppIconCircle extends StatelessWidget {
  const AppIconCircle({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.iconCircle,
      height: AppSizes.iconCircle,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: AppSizes.iconCircleIcon, color: foreground),
    );
  }
}
