import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.initials,
    required this.background,
    required this.foreground,
    this.size = AppSizes.avatar,
    this.textStyle = AppTypography.avatarInitials,
  });

  final String initials;
  final Color background;
  final Color foreground;
  final double size;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(initials, style: textStyle.copyWith(color: foreground)),
    );
  }
}
