import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/containers/app_home_header.dart';
import 'package:school_holandes/components/containers/app_stat_tile.dart';
import 'package:school_holandes/components/feedback/app_empty_state.dart';
import 'package:school_holandes/components/feedback/app_error_state.dart';
import 'package:school_holandes/components/feedback/app_refreshable.dart';
import 'package:school_holandes/components/feedback/app_status_chip.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/regent/domain/entities/control_parallel.dart';
import 'package:school_holandes/features/regent/presentation/controllers/control_board_controller.dart';

class RegentListsTab extends StatelessWidget {
  const RegentListsTab({
    super.key,
    required this.controller,
    required this.headerActions,
  });

  final ControlBoardController controller;
  final List<Widget> headerActions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppHomeHeader(
          caption: AppStrings.regentRole,
          title: AppStrings.listsToday,
          actions: headerActions,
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
                  return _buildContent(context);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    if (controller.isEmpty) {
      return AppRefreshableFill(
        onRefresh: controller.refresh,
        child: const AppEmptyState(
          icon: Icons.event_busy_outlined,
          message: AppStrings.noParallels,
        ),
      );
    }

    final pending = controller.pending;
    final taken = controller.taken;

    return AppRefreshable(
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),

      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(
            DateFormatter.longDate(controller.today),
            style: AppTypography.body,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: AppStatTile(
                value: taken.length,
                label: AppStrings.listsTaken,
                background: AppColors.successContainer,
                foreground: AppColors.onSuccessContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppStatTile(
                value: pending.length,
                label: AppStrings.pendingStat,
                background: AppColors.warningContainer,
                foreground: AppColors.onWarningContainer,
              ),
            ),
          ],
        ),
        if (pending.isNotEmpty) ..._group(AppStrings.pendingGroup, pending),
        if (taken.isNotEmpty) ..._group(AppStrings.takenGroup, taken),
      ],
    ),
    );
  }

  List<Widget> _group(String title, List<ControlParallel> items) {
    return [
      Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.md,
          bottom: AppSpacing.xs,
        ),
        child: Text(title, style: AppTypography.groupHeader),
      ),
      for (final item in items)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: _buildRow(item),
        ),
    ];
  }

  Widget _buildRow(ControlParallel item) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: AppTypography.listTitle),
                Text(
                  item.isTaken
                      ? AppStrings.absenteeCount(item.absenteeCount)
                      : AppStrings.controlPending,
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          item.isTaken
              ? const AppStatusChip(
                  label: AppStrings.classTaken,
                  icon: Icons.check,
                  background: AppColors.successContainer,
                  foreground: AppColors.onSuccessContainer,
                )
              : const AppStatusChip(
                  label: AppStrings.classPending,
                  icon: Icons.schedule,
                  background: AppColors.warningContainer,
                  foreground: AppColors.onWarningContainer,
                ),
        ],
      ),
    );
  }
}
