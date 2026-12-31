import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/feedback/app_empty_state.dart';
import 'package:school_holandes/components/feedback/app_error_state.dart';
import 'package:school_holandes/components/feedback/app_load_more.dart';
import 'package:school_holandes/components/feedback/app_refreshable.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/features/interviews/domain/entities/interview.dart';
import 'package:school_holandes/features/interviews/domain/entities/reschedule_request.dart';
import 'package:school_holandes/features/interviews/presentation/controllers/interviews_controller.dart';
import 'package:school_holandes/features/interviews/presentation/widgets/interview_card.dart';
import 'package:school_holandes/features/interviews/presentation/widgets/reschedule_sheet.dart';

class InterviewsTab extends StatelessWidget {
  const InterviewsTab({super.key, required this.controller});

  final InterviewsController controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.lg,
              AppSpacing.gutter,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.interviewsTitle,
                  style: AppTypography.screenTitle,
                ),
                Text(
                  AppStrings.interviewsSubtitle,
                  style: AppTypography.body,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                switch (controller.status) {
                  case ViewStatus.loading:
                    return const Center(child: CircularProgressIndicator());
                  case ViewStatus.failure:
                    return AppErrorState(onRetry: controller.load);
                  case ViewStatus.success:
                    return _buildList(context);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  void _notifyFailure(ScaffoldMessengerState messenger, bool succeeded) {
    if (succeeded) return;
    messenger.showSnackBar(
      const SnackBar(content: Text(AppStrings.actionFailed)),
    );
  }

  Future<void> _loadMore(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final loaded = await controller.loadMore();
    if (!loaded) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.loadError)),
      );
    }
  }

  Future<void> _confirm(BuildContext context, Interview interview) async {
    final messenger = ScaffoldMessenger.of(context);
    final succeeded = await controller.confirm(interview.id);
    _notifyFailure(messenger, succeeded);
  }

  Future<void> _reschedule(BuildContext context, Interview interview) async {
    final messenger = ScaffoldMessenger.of(context);
    final request = await showModalBottomSheet<RescheduleRequest>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const RescheduleSheet(),
    );
    if (request == null) return;

    final succeeded = await controller.reschedule(interview.id, request);
    _notifyFailure(messenger, succeeded);
  }

  Widget _buildList(BuildContext context) {
    final sections = <(String, List<Interview>, bool)>[
      (AppStrings.interviewsPendingSection, controller.pending, false),
      (AppStrings.interviewsUpcomingSection, controller.upcoming, false),
      (AppStrings.interviewsPastSection, controller.past, true),
    ].where((section) => section.$2.isNotEmpty).toList();

    if (sections.isEmpty) {
      return AppRefreshableFill(
        onRefresh: controller.refresh,
        child: const AppEmptyState(
          icon: Icons.event_outlined,
          message: AppStrings.noInterviews,
        ),
      );
    }

    return AppRefreshable(
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),

      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md,
      ),
      children: [
        for (final section in sections) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxs,
              AppSpacing.md,
              AppSpacing.xxs,
              AppSpacing.xs,
            ),
            child: Text(section.$1, style: AppTypography.groupHeader),
          ),
          for (final interview in section.$2)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.snug),
              child: InterviewCard(
                interview: interview,
                isPast: section.$3,
                isBusy: controller.busyId == interview.id,
                onConfirm: () => _confirm(context, interview),
                onReschedule: () => _reschedule(context, interview),
              ),
            ),
        ],
        AppLoadMore(
          hasMore: controller.hasMore,
          isLoading: controller.isLoadingMore,
          onPressed: () => _loadMore(context),
        ),
      ],
    ),
    );
  }
}
