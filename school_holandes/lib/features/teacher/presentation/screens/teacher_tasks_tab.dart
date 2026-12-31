import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_filter_chip.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/containers/app_home_header.dart';
import 'package:school_holandes/components/feedback/app_empty_state.dart';
import 'package:school_holandes/components/feedback/app_error_state.dart';
import 'package:school_holandes/components/inputs/app_text_field.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_student.dart';
import 'package:school_holandes/features/teacher/presentation/controllers/missing_tasks_controller.dart';

class TeacherTasksTab extends StatefulWidget {
  const TeacherTasksTab({
    super.key,
    required this.controller,
    required this.caption,
  });

  final MissingTasksController controller;
  final String caption;

  @override
  State<TeacherTasksTab> createState() => _TeacherTasksTabState();
}

class _TeacherTasksTabState extends State<TeacherTasksTab> {
  final _descriptionController = TextEditingController();

  MissingTasksController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _descriptionController.addListener(_onDescriptionChanged);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _onDescriptionChanged() => setState(() {});

  bool get _canSubmit {
    return _descriptionController.text.trim().isNotEmpty &&
        _controller.selectedCount > 0;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;

    final messenger = ScaffoldMessenger.of(context);
    final saved = await _controller.submit(_descriptionController.text.trim());
    if (saved) _descriptionController.clear();
    messenger.showSnackBar(
      SnackBar(
        content: Text(saved ? AppStrings.taskRegistered : AppStrings.taskFailed),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppHomeHeader(
          caption: widget.caption,
          title: AppStrings.missingTasksTitle,
          actions: const [],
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
                  return _buildContent();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_controller.slots.isEmpty) {
      return const AppEmptyState(
        icon: Icons.event_busy_outlined,
        message: AppStrings.noClassesToday,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const Text(AppStrings.pickClass, style: AppTypography.label),
        const SizedBox(height: AppSpacing.xxs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final slot in _controller.slots)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: AppFilterChip(
                    label: AppStrings.classTitle(slot.subject, slot.parallel),
                    selected: slot == _controller.selectedSlot,
                    onTap: () => _controller.selectSlot(slot),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: AppStrings.whichTask,
          icon: Icons.edit_outlined,
          controller: _descriptionController,
          maxLength: AppStrings.taskDescriptionMaxLength,
        ),
        const SizedBox(height: AppSpacing.xs),
        const Text(AppStrings.whoDidNotDoIt, style: AppTypography.groupHeader),
        const SizedBox(height: AppSpacing.xs),
        ..._buildStudents(),
        const SizedBox(height: AppSpacing.md),
        AppPrimaryButton(
          label: AppStrings.registerAndNotify(_controller.selectedCount),
          isLoading: _controller.isSaving,
          onPressed: _submit,
        ),
      ],
    );
  }

  List<Widget> _buildStudents() {
    switch (_controller.studentsStatus) {
      case ViewStatus.loading:
        return const [
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          ),
        ];
      case ViewStatus.failure:
        return [AppErrorState(onRetry: _controller.reloadStudents)];
      case ViewStatus.success:
        return [
          for (final student in _controller.students)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: _buildStudentRow(student),
            ),
        ];
    }
  }

  Widget _buildStudentRow(ClassStudent student) {
    final selected = _controller.isSelected(student);

    return AppCard(
      borderColor: selected ? AppColors.onAccentContainer : AppColors.cardBorder,
      onTap: () => _controller.toggle(student),
      child: Row(
        children: [
          Icon(
            selected ? Icons.check_box : Icons.check_box_outline_blank,
            size: AppSizes.checkIcon,
            color: selected
                ? AppColors.onAccentContainer
                : AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(student.fullName, style: AppTypography.listTitle),
          ),
        ],
      ),
    );
  }
}
