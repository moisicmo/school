import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_colors.dart';

class AppFonts {
  const AppFonts._();

  static const primary = 'Poppins';
}

class AppFontSizes {
  const AppFontSizes._();

  static const double display = 28;
  static const double screenTitle = 24;
  static const double heading = 20;
  static const double large = 16;
  static const double headerTitle = 27;
  static const double title = 22;
  static const double subtitle = 17;
  static const double bodyLarge = 15;
  static const double body = 14;
  static const double caption = 13;
  static const double small = 12;
  static const double micro = 11;
  static const double dateDay = 30;
  static const double profileInitials = 26;
}

class AppLineHeights {
  const AppLineHeights._();

  static const double normal = 1.4;
  static const double tight = 1;
  static const double dense = 1.05;
}

class AppTypography {
  const AppTypography._();

  static const headerTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.headerTitle,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.onPrimary,
  );

  static const headerSubtitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.bodyLarge,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.onPrimaryMuted,
  );

  static const greeting = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.title,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.onPrimary,
  );

  static const greetingCaption = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.micro,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.onPrimaryMuted,
  );

  static const title = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.title,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const cardTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.subtitle,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const sectionTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.bodyLarge,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const rowTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.bodyLarge,
    fontWeight: FontWeight.w600,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const rowCaption = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.caption,
    fontWeight: FontWeight.w600,
    height: AppLineHeights.normal,
    color: AppColors.textSecondary,
  );

  static const body = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.body,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.textSecondary,
  );

  static const caption = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.caption,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.textSecondary,
  );

  static const input = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.body,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const label = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.caption,
    fontWeight: FontWeight.w600,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const button = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.bodyLarge,
    fontWeight: FontWeight.w700,
  );

  static const banner = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.caption,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.onSecondary,
  );

  static const error = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.caption,
    fontWeight: FontWeight.w500,
    height: AppLineHeights.normal,
    color: AppColors.error,
  );

  static const studentName = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.bodyLarge,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const studentGrade = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.micro,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.textSecondary,
  );

  static const avatarInitials = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.small,
    fontWeight: FontWeight.w700,
  );

  static const chip = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.small,
    fontWeight: FontWeight.w600,
  );

  static const statValue = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.display,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.tight,
  );

  static const statLabel = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.caption,
    fontWeight: FontWeight.w600,
    height: AppLineHeights.normal,
  );

  static const badge = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.micro,
    fontWeight: FontWeight.w700,
    color: AppColors.onBadge,
  );

  static const screenTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.screenTitle,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const heading = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.heading,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const incidentTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.large,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const avatarInitialsLarge = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.large,
    fontWeight: FontWeight.w700,
  );

  static const noticeTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.body,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const noticeMessage = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.caption,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.textMessage,
  );

  static const noticeMessageBold = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.caption,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.textMessage,
  );

  static const micro = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.micro,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.textSecondary,
  );

  static const newLabel = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.small,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.primary,
  );

  static const groupHeader = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.small,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.textSecondary,
  );

  static const headerBarTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.subtitle,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.onPrimary,
  );

  static const avatarInitialsXLarge = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.profileInitials,
    fontWeight: FontWeight.w700,
  );

  static const profileName = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.heading,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.onPrimary,
  );

  static const profileRole = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.caption,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.onPrimaryMuted,
  );

  static const listTitle = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.body,
    fontWeight: FontWeight.w600,
    height: AppLineHeights.normal,
    color: AppColors.textPrimary,
  );

  static const textButton = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.body,
    fontWeight: FontWeight.w600,
  );

  static const footnote = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.small,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.textSecondary,
  );

  static const secondaryButton = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.body,
    fontWeight: FontWeight.w700,
  );

  static const dateBoxLabel = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.small,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.normal,
    color: AppColors.onSecondary,
  );

  static const dateBoxDay = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.dateDay,
    fontWeight: FontWeight.w700,
    height: AppLineHeights.dense,
    color: AppColors.onSecondary,
  );

  static const filterChip = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.body,
    fontWeight: FontWeight.w600,
  );

  static const delivery = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.body,
    fontWeight: FontWeight.w400,
    height: AppLineHeights.normal,
    color: AppColors.onSuccessContainer,
  );

  static const navLabel = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.micro,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static const navLabelSelected = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.micro,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );
}
