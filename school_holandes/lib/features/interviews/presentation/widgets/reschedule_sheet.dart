import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/inputs/app_text_field.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/interviews/domain/entities/reschedule_request.dart';

class RescheduleSheet extends StatefulWidget {
  const RescheduleSheet({super.key});

  @override
  State<RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<RescheduleSheet> {
  static const _maxDaysAhead = 365;
  static const _firstOffsetDays = 1;

  final _noteController = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = now.add(const Duration(days: _firstOffsetDays));
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? first,
      firstDate: first,
      lastDate: now.add(const Duration(days: _maxDaysAhead)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 15, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  void _submit() {
    final date = _date;
    final time = _time;
    if (date == null || time == null) return;

    final note = _noteController.text.trim();
    Navigator.of(context).pop(
      RescheduleRequest(
        suggestedAt: DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        ),
        note: note.isEmpty ? null : note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final date = _date;
    final time = _time;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(AppStrings.askAnotherDate, style: AppTypography.heading),
              const SizedBox(height: AppSpacing.md),
              _buildTile(
                icon: Icons.calendar_today_outlined,
                text: date == null
                    ? AppStrings.pickDate
                    : DateFormatter.longDate(date),
                onTap: _pickDate,
              ),
              const SizedBox(height: AppSpacing.xs),
              _buildTile(
                icon: Icons.schedule,
                text: time == null
                    ? AppStrings.pickTime
                    : DateFormatter.time(
                        DateTime(0, 1, 1, time.hour, time.minute),
                      ),
                onTap: _pickTime,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: AppStrings.noteLabel,
                icon: Icons.edit_outlined,
                controller: _noteController,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: AppStrings.sendRequest,
                onPressed: date == null || time == null ? () {} : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: AppSizes.detailIcon, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Text(text, style: AppTypography.rowTitle),
        ],
      ),
    );
  }
}
