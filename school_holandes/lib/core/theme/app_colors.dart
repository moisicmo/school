import 'package:material_ui/material_ui.dart';

class AvatarColors {
  const AvatarColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

class AppColors {
  const AppColors._();

  static const primary = Color(0xFF21366F);
  static const primaryDark = Color(0xFF12295A);
  static const onPrimary = Color(0xFFFFFFFF);
  static const onPrimaryMuted = Color(0xFFD6E0F5);

  static const secondary = Color(0xFFE8EEF9);
  static const onSecondary = Color(0xFF12295A);

  static const background = Color(0xFFF5F7FB);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF141C33);
  static const textSecondary = Color(0xFF5B6178);
  static const border = Color(0xFFC9CCDD);
  static const chipBorder = Color(0xFFD5D8E6);
  static const cardBorder = Color(0xFFE9EDF5);

  static const headerAccent = Color(0xFFB42B2F);
  static const badge = Color(0xFFC4291D);
  static const onBadge = Color(0xFFFFFFFF);

  static const danger = Color(0xFFA3252A);
  static const error = Color(0xFFB3261E);
  static const onError = Color(0xFFFFFFFF);

  static const successContainer = Color(0xFFDCFCE7);
  static const onSuccessContainer = Color(0xFF166534);
  static const errorContainer = Color(0xFFFDECEA);
  static const onErrorContainer = Color(0xFFB42318);
  static const warningContainer = Color(0xFFFEF3C7);
  static const onWarningContainer = Color(0xFF92400E);
  static const infoContainer = Color(0xFFE0F2FE);
  static const onInfoContainer = Color(0xFF075985);
  static const accentContainer = Color(0xFFEDE9FE);
  static const onAccentContainer = Color(0xFF5B21B6);

  static const neutralContainer = Color(0xFFE2E8F0);
  static const onNeutralContainer = Color(0xFF334155);

  static const textMessage = Color(0xFF3D4258);
  static const highlightBorder = Color(0xFFBFCDEC);

  static const shadowSoft =Color(0x120F2350);
  static const shadowStrong = Color(0x290F2350);

  static const avatars = <AvatarColors>[
    AvatarColors(
      background: Color(0xFFFCE7F3),
      foreground: Color(0xFF9D174D),
    ),
    AvatarColors(
      background: Color(0xFFDBEAFE),
      foreground: Color(0xFF1E40AF),
    ),
    AvatarColors(
      background: Color(0xFFDCFCE7),
      foreground: Color(0xFF166534),
    ),
    AvatarColors(
      background: Color(0xFFFEF3C7),
      foreground: Color(0xFF92400E),
    ),
  ];
}
