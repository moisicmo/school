import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppStatTile extends StatelessWidget {
  const AppStatTile({
    super.key,
    required this.value,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final int value;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: AppTypography.statValue.copyWith(color: foreground),
          ),
          const SizedBox(height: AppSpacing.tight),
          Text(
            label,
            style: AppTypography.statLabel.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}
