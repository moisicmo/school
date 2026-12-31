import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/feedback/app_avatar.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/communications/domain/entities/communication.dart';
import 'package:school_holandes/features/communications/domain/entities/communication_recipient.dart';

class CommunicationCard extends StatefulWidget {
  const CommunicationCard({
    super.key,
    required this.communication,
    required this.avatarColorsFor,
    required this.isConfirming,
    required this.onConfirm,
  });

  final Communication communication;
  final AvatarColors Function(int studentCode) avatarColorsFor;
  final bool isConfirming;
  final VoidCallback onConfirm;

  @override
  State<CommunicationCard> createState() => _CommunicationCardState();
}

class _CommunicationCardState extends State<CommunicationCard> {
  static const _collapsedLines = 2;

  bool _isExpanded = false;

  Communication get communication => widget.communication;

  void _toggle() => setState(() => _isExpanded = !_isExpanded);

  @override
  Widget build(BuildContext context) {
    final pending = communication.isPending;

    return AppCard(
      onTap: pending ? null : _toggle,
      borderColor: pending ? AppColors.highlightBorder : AppColors.cardBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(pending),
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.snug,
              bottom: AppSpacing.xxs,
            ),
            child: Text(
              communication.title,
              style: pending
                  ? AppTypography.cardTitle
                  : AppTypography.sectionTitle,
            ),
          ),
          if (pending) ..._buildPendingBody() else _buildConfirmedBody(),
        ],
      ),
    );
  }

  Widget _buildHeader(bool pending) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: _buildSenderChip(pending)),
        const SizedBox(width: AppSpacing.xs),
        Text(
          DateFormatter.relativeLabel(communication.sentAt, DateTime.now()),
          style: AppTypography.micro,
        ),
      ],
    );
  }

  Widget _buildSenderChip(bool pending) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.snug,
        vertical: AppSpacing.xxs,
      ),
      decoration: ShapeDecoration(
        color: pending ? AppColors.secondary : AppColors.neutralContainer,
        shape: const StadiumBorder(),
      ),
      child: Text(
        communication.sender,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.chip.copyWith(
          color: pending ? AppColors.primary : AppColors.onNeutralContainer,
        ),
      ),
    );
  }

  List<Widget> _buildPendingBody() {
    return [
      Text(communication.message, style: AppTypography.noticeMessage),
      if (communication.recipients.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.snug,
            bottom: AppSpacing.cozy,
          ),
          child: _buildRecipients(),
        )
      else
        const SizedBox(height: AppSpacing.cozy),
      AppPrimaryButton(
        label: AppStrings.confirmRead,
        isLoading: widget.isConfirming,
        onPressed: widget.onConfirm,
      ),
    ];
  }

  Widget _buildRecipients() {
    final recipients = communication.recipients;
    final names = recipients.map((recipient) => recipient.firstName).join(', ');

    return Row(
      children: [
        for (final recipient in recipients) ...[
          _buildAvatar(recipient),
          const SizedBox(width: AppSpacing.xxs),
        ],
        const SizedBox(width: AppSpacing.xxs),
        Expanded(
          child: Text(AppStrings.communicationFor(names), style: AppTypography.caption),
        ),
      ],
    );
  }

  Widget _buildAvatar(CommunicationRecipient recipient) {
    final colors = widget.avatarColorsFor(recipient.code);
    return AppAvatar(
      initials: recipient.initials,
      background: colors.background,
      foreground: colors.foreground,
      size: AppSizes.recipientAvatar,
    );
  }

  Widget _buildConfirmedBody() {
    final message = Text(
      communication.message,
      maxLines: _isExpanded ? null : _collapsedLines,
      overflow: _isExpanded ? null : TextOverflow.ellipsis,
      style: AppTypography.noticeMessage,
    );
    if (!communication.isConfirmed) return message;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        message,
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            const Icon(
              Icons.check,
              size: AppSizes.confirmedIcon,
              color: AppColors.onSuccessContainer,
            ),
            const SizedBox(width: AppSpacing.tight),
            Text(
              AppStrings.communicationRead,
              style: AppTypography.rowCaption.copyWith(
                color: AppColors.onSuccessContainer,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
