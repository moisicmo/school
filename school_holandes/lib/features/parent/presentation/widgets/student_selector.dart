import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/feedback/app_avatar.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/features/parent/domain/entities/student.dart';

class StudentSelector extends StatelessWidget {
  const StudentSelector({
    super.key,
    required this.students,
    required this.selectedCode,
    required this.onSelected,
  });

  final List<Student> students;
  final int? selectedCode;
  final ValueChanged<Student> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var index = 0; index < students.length; index++) ...[
            if (index > 0) const SizedBox(width: AppSpacing.snug),
            _StudentChip(
              student: students[index],
              colors: AppColors.avatars[index % AppColors.avatars.length],
              selected: students[index].code == selectedCode,
              onTap: () => onSelected(students[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class _StudentChip extends StatelessWidget {
  const _StudentChip({
    required this.student,
    required this.colors,
    required this.selected,
    required this.onTap,
  });

  final Student student;
  final AvatarColors colors;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.card);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.secondary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.chipBorder,
            width: selected
                ? AppSizes.studentChipBorderSelected
                : AppSizes.studentChipBorder,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            width: AppSizes.studentChipWidth,
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Row(
              children: [
                AppAvatar(
                  initials: student.initials,
                  background: colors.background,
                  foreground: colors.foreground,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.firstName,
                        style: AppTypography.studentName,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        student.grade,
                        style: AppTypography.studentGrade,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
