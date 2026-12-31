import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/buttons/app_secondary_button.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/feedback/app_avatar.dart';
import 'package:school_holandes/components/feedback/app_status_chip.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/interviews/domain/entities/interview.dart';
import 'package:school_holandes/features/interviews/domain/entities/interview_status.dart';

class InterviewCard extends StatelessWidget {
  const InterviewCard({
    super.key,
    required this.interview,
    required this.isPast,
    required this.isBusy,
    required this.onConfirm,
    required this.onReschedule,
  });

  final Interview interview;
  final bool isPast;
  final bool isBusy;
  final VoidCallback onConfirm;
  final VoidCallback onReschedule;

  @override
  Widget build(BuildContext context) {
    if (isPast) return _buildPast();
    if (interview.needsResponse) return _buildPending();
    return _buildUpcoming();
  }

  Widget _buildPending() {
    return AppCard(
      borderColor: AppColors.highlightBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(nameStyle: AppTypography.incidentTitle),
          const SizedBox(height: AppSpacing.sm),
          _buildSchedule(),
          if (interview.reason.isNotEmpty) _buildReason(),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppPrimaryButton(
                  label: AppStrings.confirmInterview,
                  isLoading: isBusy,
                  onPressed: onConfirm,
                ),
              ),
              const SizedBox(width: AppSpacing.snug),
              Expanded(
                child: AppSecondaryButton(
                  label: AppStrings.askAnotherDate,
                  onPressed: isBusy ? null : onReschedule,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpcoming() {
    return AppCard(
      child: Row(
        children: [
          _buildAvatar(),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(interview.teacher, style: AppTypography.sectionTitle),
                Text(
                  AppStrings.aboutStudent(interview.studentFirstName),
                  style: AppTypography.caption,
                ),
                if (interview.scheduledAt != null)
                  Text(_dateLine(), style: AppTypography.rowCaption),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          _buildStatusChip(),
        ],
      ),
    );
  }

  Widget _buildPast() {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${interview.teacher} · '
                  '${AppStrings.aboutStudent(interview.studentFirstName)}',
                  style: AppTypography.noticeTitle,
                ),
                if (interview.scheduledAt != null)
                  Text(_dateLine(), style: AppTypography.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.snug),
          _buildStatusChip(),
        ],
      ),
    );
  }

  Widget _buildHeader({required TextStyle nameStyle}) {
    return Row(
      children: [
        _buildAvatar(),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(interview.teacher, style: nameStyle),
              Text(
                AppStrings.aboutStudent(interview.studentFirstName),
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        _buildStatusChip(),
      ],
    );
  }

  Widget _buildAvatar() {
    return AppAvatar(
      initials: interview.teacherInitials,
      background: AppColors.neutralContainer,
      foreground: AppColors.onNeutralContainer,
      size: AppSizes.avatarLarge,
      textStyle: AppTypography.avatarInitialsLarge,
    );
  }

  Widget _buildSchedule() {
    final date = interview.scheduledAt;
    if (date == null) return const SizedBox.shrink();

    return Row(
      children: [
        Container(
          width: AppSizes.dateBoxWidth,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(AppRadius.field),
          ),
          child: Column(
            children: [
              Text(
                AppStrings.weekdaysShort[date.weekday - 1].toUpperCase(),
                style: AppTypography.dateBoxLabel,
              ),
              Text('${date.day}', style: AppTypography.dateBoxDay),
              Text(
                AppStrings.monthsShort[date.month - 1].toUpperCase(),
                style: AppTypography.dateBoxLabel,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow(Icons.schedule, DateFormatter.time(date), true),
              if (interview.place != null) ...[
                const SizedBox(height: AppSpacing.tight),
                _buildDetailRow(Icons.place_outlined, interview.place!, false),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String text, bool bold) {
    return Row(
      children: [
        Icon(
          icon,
          size: AppSizes.detailIcon,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: bold ? AppTypography.noticeTitle : AppTypography.input,
          ),
        ),
      ],
    );
  }

  Widget _buildReason() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.snug,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.reasonBox),
      ),
      child: Text(interview.reason, style: AppTypography.noticeMessage),
    );
  }

  Widget _buildStatusChip() {
    switch (interview.status) {
      case InterviewStatus.proposed:
        return const AppStatusChip(
          label: AppStrings.interviewPending,
          icon: Icons.schedule,
          background: AppColors.warningContainer,
          foreground: AppColors.onWarningContainer,
        );
      case InterviewStatus.confirmed:
        return isPast
            ? const AppStatusChip(
                label: AppStrings.interviewDone,
                icon: Icons.check,
                background: AppColors.neutralContainer,
                foreground: AppColors.onNeutralContainer,
              )
            : const AppStatusChip(
                label: AppStrings.interviewConfirmed,
                icon: Icons.check,
                background: AppColors.successContainer,
                foreground: AppColors.onSuccessContainer,
              );
      case InterviewStatus.rejected:
        return const AppStatusChip(
          label: AppStrings.interviewRejected,
          icon: Icons.close,
          background: AppColors.errorContainer,
          foreground: AppColors.onErrorContainer,
        );
      case InterviewStatus.requested:
      case InterviewStatus.rescheduleRequested:
        return const AppStatusChip(
          label: AppStrings.interviewWaiting,
          icon: Icons.hourglass_empty,
          background: AppColors.neutralContainer,
          foreground: AppColors.onNeutralContainer,
        );
    }
  }

  String _dateLine() {
    final date = interview.scheduledAt!;
    return '${DateFormatter.shortDate(date)} · ${DateFormatter.time(date)}';
  }
}
