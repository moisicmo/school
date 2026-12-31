import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/components/buttons/app_secondary_button.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/containers/app_list_row.dart';
import 'package:school_holandes/components/containers/app_profile_header.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/features/auth/domain/usecases/logout_use_case.dart';
import 'package:school_holandes/features/teacher/domain/entities/teacher_profile.dart';

class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({
    super.key,
    required this.logoutUseCase,
    required this.profile,
  });

  final LogoutUseCase logoutUseCase;
  final TeacherProfile? profile;

  Map<String, List<String>> get _parallelsBySubject {
    final result = <String, List<String>>{};
    for (final assignment in profile?.assignments ?? const []) {
      result.putIfAbsent(assignment.subject, () => []).add(assignment.parallel);
    }
    return result;
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    await logoutUseCase();
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final email = profile?.email;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppProfileHeader(
            title: AppStrings.profileTitle,
            initials: profile?.initials ?? '',
            name: profile?.fullName ?? AppStrings.teacherRole,
            role: AppStrings.teacherRole,
            onBack: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (profile != null) ...[
                  _buildSubjects(),
                  const SizedBox(height: AppSpacing.sm),
                ],
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.cozy,
                    vertical: AppSpacing.tight,
                  ),
                  child: Column(
                    children: [
                      if (email != null)
                        AppListRow(
                          icon: Icons.mail_outline,
                          title: AppStrings.emailLabel,
                          subtitle: email,
                        ),
                      AppListRow(
                        icon: Icons.lock_outline,
                        title: AppStrings.changePassword,
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.changePassword),
                      ),
                    ],
                  ),
                ),
              ],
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
              child: AppSecondaryButton(
                label: AppStrings.logout,
                icon: Icons.logout,
                color: AppColors.danger,
                onPressed: () => _logout(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjects() {
    final entries = _parallelsBySubject.entries.toList();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.mySubjects, style: AppTypography.noticeTitle),
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.key, style: AppTypography.listTitle),
                  Text(entry.value.join(', '), style: AppTypography.caption),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
