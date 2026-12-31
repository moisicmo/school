import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_delivery.dart';

class DeliveriesCard extends StatelessWidget {
  const DeliveriesCard({super.key, required this.deliveries});

  final List<NoticeDelivery> deliveries;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.howWeNotified,
            style: AppTypography.noticeTitle,
          ),
          const SizedBox(height: AppSpacing.tight),
          for (final delivery in deliveries)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Row(
                children: [
                  const Icon(
                    Icons.check,
                    size: AppSizes.deliveryIcon,
                    color: AppColors.onSuccessContainer,
                  ),
                  const SizedBox(width: AppSpacing.snug),
                  Expanded(
                    child: Text(
                      _label(delivery),
                      style: AppTypography.delivery,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _label(NoticeDelivery delivery) {
    final time = DateFormatter.time(delivery.sentAt);
    switch (delivery.channel) {
      case DeliveryChannel.push:
        return AppStrings.pushDelivery(time);
      case DeliveryChannel.email:
        return AppStrings.emailDelivery(time);
    }
  }
}
