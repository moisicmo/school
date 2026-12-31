import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/feedback/app_error_state.dart';
import 'package:school_holandes/components/navigation/app_back_bar.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/core/utils/route_context.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_roster_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/submit_attendance_use_case.dart';
import 'package:school_holandes/features/teacher/presentation/controllers/attendance_controller.dart';
import 'package:school_holandes/features/teacher/presentation/screens/class_slot_args.dart';
import 'package:school_holandes/features/teacher/presentation/widgets/attendance_student_card.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({
    super.key,
    required this.getRosterUseCase,
    required this.submitAttendanceUseCase,
    required this.args,
  });

  final GetRosterUseCase getRosterUseCase;
  final SubmitAttendanceUseCase submitAttendanceUseCase;
  final ClassSlotArgs args;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late final AttendanceController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AttendanceController(
      getRoster: widget.getRosterUseCase,
      submitAttendance: widget.submitAttendanceUseCase,
      slot: widget.args.slot,
    )..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final absences = _controller.absences;
    final delays = _controller.delays;

    final saved = await _controller.save();
    if (saved) {
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.attendanceSaved(absences, delays))),
      );
      if (mounted && context.isOnCurrentRoute) navigator.pop(true);
      return;
    }
    final message = _controller.errorMessage;
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _confirmDiscard() async {
    final navigator = Navigator.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.discardAttendanceTitle),
        content: const Text(AppStrings.discardAttendanceBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppStrings.discard),
          ),
        ],
      ),
    );
    if (discard == true && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) => PopScope<Object?>(
        canPop: !_controller.hasChanges,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _confirmDiscard();
        },
        child: child!,
      ),
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final slot = widget.args.slot;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.sm,
                0,
              ),
              child: AppBackBar(
                title: AppStrings.classTitle(slot.subject, slot.parallel),
                onBack: () => Navigator.of(context).maybePop(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
              child: Text(
                AppStrings.attendanceSubtitle(
                  DateFormatter.shortDate(slot.date),
                  slot.startTime,
                  slot.endTime,
                ),
                style: AppTypography.body,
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
                      return _buildList();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.sm,
            AppSpacing.xs,
            0,
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  AppStrings.markOnlyAbsences,
                  style: AppTypography.groupHeader,
                ),
              ),
              TextButton(
                onPressed: _controller.markAllPresent,
                child: const Text(AppStrings.allPresent),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            itemCount: _controller.students.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
            itemBuilder: (context, index) {
              final student = _controller.students[index];
              return AttendanceStudentCard(
                student: student,
                mark: _controller.markOf(student),
                onMarkSelected: (mark) => _controller.setMark(student, mark),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: AppPrimaryButton(
              label: AppStrings.saveList,
              isLoading: _controller.isSaving,
              onPressed: _save,
            ),
          ),
        ),
      ],
    );
  }
}
