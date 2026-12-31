import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_filter_chip.dart';
import 'package:school_holandes/components/feedback/app_empty_state.dart';
import 'package:school_holandes/components/feedback/app_error_state.dart';
import 'package:school_holandes/components/feedback/app_load_more.dart';
import 'package:school_holandes/components/feedback/app_refreshable.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/features/notices/domain/entities/notice.dart';
import 'package:school_holandes/features/notices/presentation/controllers/notices_controller.dart';
import 'package:school_holandes/features/notices/presentation/widgets/notice_card.dart';

class NoticesTab extends StatelessWidget {
  const NoticesTab({
    super.key,
    required this.controller,
    required this.onOpenNotice,
  });

  final NoticesController controller;
  final ValueChanged<Notice> onOpenNotice;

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
                Text(AppStrings.noticesTitle, style: AppTypography.screenTitle),
                Text(AppStrings.noticesSubtitle, style: AppTypography.body),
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

  Future<void> _loadMore(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final loaded = await controller.loadMore();
    if (!loaded) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.loadError)),
      );
    }
  }

  Widget _buildList(BuildContext context) {
    final groups = controller.groups;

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
        _buildFilters(),
        if (groups.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xxl),
            child: AppEmptyState(
              icon: Icons.notifications_none,
              message: AppStrings.noNotices,
            ),
          ),
        for (final group in groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxs,
              AppSpacing.md,
              AppSpacing.xxs,
              AppSpacing.xs,
            ),
            child: Text(group.label, style: AppTypography.groupHeader),
          ),
          for (final notice in group.notices)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.snug),
              child: NoticeCard(
                notice: notice,
                onTap: notice.hasDetail || notice.isNew
                    ? () => onOpenNotice(notice)
                    : null,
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

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          AppFilterChip(
            label: AppStrings.filterAll,
            selected: controller.selectedStudentCode == null,
            onTap: () => controller.selectStudent(null),
          ),
          for (final student in controller.students) ...[
            const SizedBox(width: AppSpacing.xs),
            AppFilterChip(
              label: student.firstName,
              selected: controller.selectedStudentCode == student.code,
              onTap: () => controller.selectStudent(student.code),
            ),
          ],
        ],
      ),
    );
  }
}
