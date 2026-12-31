import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_mark.dart';
import 'package:school_holandes/features/teacher/domain/entities/roster_student.dart';
import 'package:school_holandes/features/teacher/presentation/widgets/attendance_mark_style.dart';

class AttendanceStudentCard extends StatelessWidget {
  const AttendanceStudentCard({
    super.key,
    required this.student,
    required this.mark,
    required this.onMarkSelected,
  });

  final RosterStudent student;
  final AttendanceMark mark;
  final ValueChanged<AttendanceMark> onMarkSelected;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(student.fullName, style: AppTypography.listTitle),
          const SizedBox(height: AppSpacing.xs),
          if (student.hasLicense)
            const Text(AppStrings.validLicense, style: AppTypography.rowCaption)
          else
            Row(
              children: [
                for (final option in AttendanceMark.values)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: option == AttendanceMark.values.last
                            ? 0
                            : AppSpacing.xxs,
                      ),
                      child: _MarkButton(
                        mark: option,
                        selected: option == mark,
                        onTap: () => onMarkSelected(option),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MarkButton extends StatelessWidget {
  const _MarkButton({
    required this.mark,
    required this.selected,
    required this.onTap,
  });

  final AttendanceMark mark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.markButton);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? AttendanceMarkStyle.background(mark)
            : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected
                ? AttendanceMarkStyle.foreground(mark)
                : AppColors.chipBorder,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            height: AppSizes.markButtonHeight,
            alignment: Alignment.center,
            child: FittedBox(
              child: Text(
                AttendanceMarkStyle.label(mark),
                style: AppTypography.chip.copyWith(
                  color: selected
                      ? AttendanceMarkStyle.foreground(mark)
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
