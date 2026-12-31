import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_circle_icon_button.dart';
import 'package:school_holandes/components/containers/app_home_header.dart';
import 'package:school_holandes/components/feedback/app_empty_state.dart';
import 'package:school_holandes/components/feedback/app_error_state.dart';
import 'package:school_holandes/components/feedback/app_refreshable.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/presentation/controllers/teacher_classes_controller.dart';
import 'package:school_holandes/features/teacher/presentation/widgets/class_card.dart';

class TeacherClassesTab extends StatelessWidget {
  const TeacherClassesTab({
    super.key,
    required this.controller,
    required this.caption,
    required this.onOpenSlot,
    required this.onOpenProfile,
  });

  final TeacherClassesController controller;
  final String caption;
  final ValueChanged<ClassSlot> onOpenSlot;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppHomeHeader(
          caption: caption,
          title: AppStrings.myClassesToday,
          actions: [
            AppCircleIconButton(
              icon: Icons.person_outline,
              tooltip: AppStrings.myProfile,
              onPressed: onOpenProfile,
            ),
          ],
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
                  return _buildList();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildList() {
    final slots = controller.slots;
    if (slots.isEmpty) {
      return AppRefreshableFill(
        onRefresh: controller.refresh,
        child: const AppEmptyState(
          icon: Icons.event_busy_outlined,
          message: AppStrings.noClassesToday,
        ),
      );
    }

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
        for (final slot in slots)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: ClassCard(slot: slot, onTap: () => onOpenSlot(slot)),
          ),
        const SizedBox(height: AppSpacing.xs),
        const Text(AppStrings.classesHint, style: AppTypography.caption),
      ],
    ),
    );
  }
}
