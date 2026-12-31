import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/feedback/app_icon_circle.dart';
import 'package:school_holandes/components/feedback/app_status_chip.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/notices/domain/entities/notice.dart';
import 'package:school_holandes/features/notices/presentation/mappers/notice_appearance.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.notice, this.onTap});

  final Notice notice;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final appearance = notice.appearance;

    return AppCard(
      onTap: onTap,
      borderColor: notice.isNew
          ? AppColors.highlightBorder
          : AppColors.cardBorder,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconCircle(
            icon: appearance.icon,
            background: appearance.background,
            foreground: appearance.foreground,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notice.title,
                        style: AppTypography.noticeTitle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.snug),
                    Text(
                      DateFormatter.time(notice.createdAt),
                      style: AppTypography.micro,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.hairline,
                    bottom: AppSpacing.xs,
                  ),
                  child: Text(
                    notice.message,
                    style: AppTypography.noticeMessage,
                  ),
                ),
                Wrap(
                  spacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AppStatusChip(
                      label: notice.tagLabel,
                      icon: appearance.icon,
                      background: appearance.background,
                      foreground: appearance.foreground,
                    ),
                    if (notice.isNew)
                      const Text(
                        AppStrings.newNotice,
                        style: AppTypography.newLabel,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
