import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_filter_chip.dart';
import 'package:school_holandes/components/feedback/app_empty_state.dart';
import 'package:school_holandes/components/feedback/app_error_state.dart';
import 'package:school_holandes/components/feedback/app_load_more.dart';
import 'package:school_holandes/components/feedback/app_refreshable.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/features/communications/presentation/controllers/communications_controller.dart';
import 'package:school_holandes/features/communications/presentation/widgets/communication_card.dart';

class CommunicationsTab extends StatelessWidget {
  const CommunicationsTab({
    super.key,
    required this.controller,
    required this.avatarColorsFor,
  });

  final CommunicationsController controller;
  final AvatarColors Function(int studentCode) avatarColorsFor;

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
                  AppStrings.communicationsTitle,
                  style: AppTypography.screenTitle,
                ),
                Text(
                  AppStrings.communicationsSubtitle,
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

  Future<void> _loadMore(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final loaded = await controller.loadMore();
    if (!loaded) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.loadError)),
      );
    }
  }

  Future<void> _confirm(BuildContext context, String id) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await controller.confirm(id);
    if (!confirmed) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.confirmFailed)),
      );
    }
  }

  Widget _buildList(BuildContext context) {
    final items = controller.visible;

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
        const SizedBox(height: AppSpacing.snug),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxl),
            child: AppEmptyState(
              icon: Icons.mail_outline,
              message: controller.onlyPending
                  ? AppStrings.noPendingCommunications
                  : AppStrings.noCommunications,
            ),
          ),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.snug),
            child: CommunicationCard(
              communication: item,
              avatarColorsFor: avatarColorsFor,
              isConfirming: controller.confirmingId == item.id,
              onConfirm: () => _confirm(context, item.id),
            ),
          ),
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
            selected: !controller.onlyPending,
            onTap: () => controller.showOnlyPending(false),
          ),
          const SizedBox(width: AppSpacing.xs),
          AppFilterChip(
            label: AppStrings.pendingFilter(controller.pendingCount),
            selected: controller.onlyPending,
            onTap: () => controller.showOnlyPending(true),
          ),
        ],
      ),
    );
  }
}
