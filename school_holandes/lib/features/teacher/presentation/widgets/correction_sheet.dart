import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_filter_chip.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/inputs/app_text_field.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/validators.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_mark.dart';
import 'package:school_holandes/features/teacher/domain/entities/correction_request.dart';
import 'package:school_holandes/features/teacher/domain/entities/license_medium.dart';
import 'package:school_holandes/features/teacher/domain/entities/taken_record.dart';
import 'package:school_holandes/features/teacher/presentation/widgets/attendance_mark_style.dart';

class CorrectionSheet extends StatefulWidget {
  const CorrectionSheet({super.key, required this.record});

  final TakenRecord record;

  @override
  State<CorrectionSheet> createState() => _CorrectionSheetState();
}

class _CorrectionSheetState extends State<CorrectionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  late AttendanceMark _newMark;
  LicenseMedium _medium = LicenseMedium.inPerson;

  List<AttendanceMark> get _options {
    return AttendanceMark.values
        .where((mark) => mark != widget.record.mark)
        .toList();
  }

  bool get _needsMedium {
    return widget.record.mark == AttendanceMark.absent &&
        _newMark == AttendanceMark.license;
  }

  @override
  void initState() {
    super.initState();
    _newMark = _options.first;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      CorrectionRequest(
        recordId: widget.record.id,
        newMark: _newMark,
        reason: _reasonController.text.trim(),
        licenseMedium: _needsMedium ? _medium : null,
      ),
    );
  }

  String _mediumLabel(LicenseMedium medium) {
    switch (medium) {
      case LicenseMedium.inPerson:
        return AppStrings.mediumInPerson;
      case LicenseMedium.phone:
        return AppStrings.mediumPhone;
      case LicenseMedium.whatsapp:
        return AppStrings.mediumWhatsapp;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(AppStrings.fixMarkTitle, style: AppTypography.heading),
                Text(
                  AppStrings.currentMark(
                    widget.record.studentName,
                    AttendanceMarkStyle.label(widget.record.mark),
                  ),
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final mark in _options)
                      AppFilterChip(
                        label: AttendanceMarkStyle.label(mark),
                        selected: mark == _newMark,
                        onTap: () => setState(() => _newMark = mark),
                      ),
                  ],
                ),
                if (_needsMedium) ...[
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    AppStrings.licenseMediumLabel,
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final medium in LicenseMedium.values)
                        AppFilterChip(
                          label: _mediumLabel(medium),
                          selected: medium == _medium,
                          onTap: () => setState(() => _medium = medium),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: AppStrings.reasonRequired,
                  icon: Icons.edit_outlined,
                  controller: _reasonController,
                  validator: Validators.required,
                  maxLength: AppStrings.reasonMaxLength,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  AppStrings.correctionNote,
                  style: AppTypography.caption,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppPrimaryButton(
                  label: AppStrings.saveCorrection,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
