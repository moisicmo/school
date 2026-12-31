import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/feedback/app_error_state.dart';
import 'package:school_holandes/components/feedback/app_status_chip.dart';
import 'package:school_holandes/components/navigation/app_back_bar.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/teacher/domain/entities/correction_request.dart';
import 'package:school_holandes/features/teacher/domain/entities/taken_record.dart';
import 'package:school_holandes/features/teacher/domain/usecases/correct_record_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_taken_list_use_case.dart';
import 'package:school_holandes/features/teacher/presentation/controllers/taken_list_controller.dart';
import 'package:school_holandes/features/teacher/presentation/screens/class_slot_args.dart';
import 'package:school_holandes/features/teacher/presentation/widgets/attendance_mark_style.dart';
import 'package:school_holandes/features/teacher/presentation/widgets/correction_sheet.dart';

class TakenListScreen extends StatefulWidget {
  const TakenListScreen({
    super.key,
    required this.getTakenListUseCase,
    required this.correctRecordUseCase,
    required this.args,
  });

  final GetTakenListUseCase getTakenListUseCase;
  final CorrectRecordUseCase correctRecordUseCase;
  final ClassSlotArgs args;

  @override
  State<TakenListScreen> createState() => _TakenListScreenState();
}

class _TakenListScreenState extends State<TakenListScreen> {
  late final TakenListController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TakenListController(
      getTakenList: widget.getTakenListUseCase,
      correctRecord: widget.correctRecordUseCase,
      listId: widget.args.slot.listId!,
    )..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _correct(TakenRecord record) async {
    final messenger = ScaffoldMessenger.of(context);
    final request = await showModalBottomSheet<CorrectionRequest>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CorrectionSheet(record: record),
    );
    if (request == null) return;

    final saved = await _controller.correct(request);
    final message = saved
        ? AppStrings.correctionSaved
        : _controller.errorMessage ?? AppStrings.correctionFailed;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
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
                onBack: () => Navigator.of(context).pop(),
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
    final list = _controller.list!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xs,
            0,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Text(
            AppStrings.listTakenAt(DateFormatter.time(list.registeredAt)),
            style: AppTypography.body,
          ),
        ),
        for (final record in list.records)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: AppCard(
              onTap: () => _correct(record),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      record.studentName,
                      style: AppTypography.listTitle,
                    ),
                  ),
                  AppStatusChip(
                    label: AttendanceMarkStyle.label(record.mark),
                    icon: AttendanceMarkStyle.icon(record.mark),
                    background: AttendanceMarkStyle.background(record.mark),
                    foreground: AttendanceMarkStyle.foreground(record.mark),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
