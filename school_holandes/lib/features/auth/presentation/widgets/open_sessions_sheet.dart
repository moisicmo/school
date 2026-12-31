import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_list_row.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/auth/domain/entities/open_session.dart';

class OpenSessionsSheet extends StatelessWidget {
  const OpenSessionsSheet({super.key, required this.sessions});

  final List<OpenSession> sessions;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppStrings.deviceLimitTitle, style: AppTypography.heading),
            const Text(AppStrings.deviceLimitHint, style: AppTypography.body),
            const SizedBox(height: AppSpacing.md),
            for (final session in sessions)
              AppListRow(
                icon: Icons.smartphone_outlined,
                title: session.description,
                subtitle: AppStrings.lastUsed(
                  DateFormatter.relativeLabel(session.lastUsedAt, now),
                ),
                onTap: () => Navigator.of(context).pop(session),
              ),
          ],
        ),
      ),
    );
  }
}
