import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/feedback/app_avatar.dart';
import 'package:school_holandes/components/feedback/app_error_state.dart';
import 'package:school_holandes/components/navigation/app_back_bar.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_detail.dart';
import 'package:school_holandes/features/notices/domain/usecases/get_notice_detail_use_case.dart';
import 'package:school_holandes/features/notices/presentation/controllers/notice_detail_controller.dart';
import 'package:school_holandes/features/notices/presentation/screens/notice_detail_args.dart';
import 'package:school_holandes/features/notices/presentation/widgets/deliveries_card.dart';
import 'package:school_holandes/features/notices/presentation/widgets/incident_card.dart';

class NoticeDetailScreen extends StatefulWidget {
  const NoticeDetailScreen({
    super.key,
    required this.getNoticeDetailUseCase,
    required this.args,
  });

  final GetNoticeDetailUseCase getNoticeDetailUseCase;
  final NoticeDetailArgs args;

  @override
  State<NoticeDetailScreen> createState() => _NoticeDetailScreenState();
}

class _NoticeDetailScreenState extends State<NoticeDetailScreen> {
  late final NoticeDetailController _controller;

  @override
  void initState() {
    super.initState();
    _controller = NoticeDetailController(
      getNoticeDetail: widget.getNoticeDetailUseCase,
      noticeId: widget.args.noticeId,
    )..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.sm,
                0,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppBackBar(
                  title: AppStrings.dailySummary,
                  onBack: _close,
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  switch (_controller.status) {
                    case ViewStatus.loading:
                      return const Center(child: CircularProgressIndicator());
                    case ViewStatus.failure:
                      return AppErrorState(onRetry: _controller.load);
                    case ViewStatus.success:
                      return _buildContent(_controller.detail!);
                  }
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: AppPrimaryButton(
                label: AppStrings.viewAllNotices,
                onPressed: _close,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(NoticeDetail detail) {
    final student = widget.args.student;
    final colors = widget.args.avatarColors;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Row(
          children: [
            AppAvatar(
              initials: student.initials,
              background: colors.background,
              foreground: colors.foreground,
              size: AppSizes.avatarLarge,
              textStyle: AppTypography.avatarInitialsLarge,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${student.firstName} ${student.lastName}',
                    style: AppTypography.heading,
                  ),
                  Text(
                    detail.incidents.isEmpty
                        ? DateFormatter.longDate(detail.date)
                        : '${DateFormatter.longDate(detail.date)} · '
                              '${AppStrings.incidents(detail.incidents.length)}',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.snug),
        if (detail.incidents.isEmpty) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(detail.title, style: AppTypography.noticeTitle),
                const SizedBox(height: AppSpacing.tight),
                Text(detail.message, style: AppTypography.noticeMessage),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.snug),
        ],
        if (detail.corrections.isNotEmpty) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppStrings.correctionsTitle,
                  style: AppTypography.noticeTitle,
                ),
                for (final correction in detail.corrections)
                  Text(correction, style: AppTypography.noticeMessage),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.snug),
        ],
        for (final incident in detail.incidents) ...[
          IncidentCard(incident: incident),
          const SizedBox(height: AppSpacing.snug),
        ],
        if (detail.deliveries.isNotEmpty) ...[
          DeliveriesCard(deliveries: detail.deliveries),
          const SizedBox(height: AppSpacing.snug),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          child: Text(
            AppStrings.kardexNote(student.firstName),
            style: AppTypography.caption,
          ),
        ),
      ],
    );
  }
}
