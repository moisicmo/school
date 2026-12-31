import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_colors.dart';

class AppShadows {
  const AppShadows._();

  static const card = [
    BoxShadow(color: AppColors.shadowSoft, blurRadius: 18, offset: Offset(0, 6)),
  ];

  static const floating = [
    BoxShadow(
      color: AppColors.shadowStrong,
      blurRadius: 26,
      offset: Offset(0, 8),
    ),
  ];
}
