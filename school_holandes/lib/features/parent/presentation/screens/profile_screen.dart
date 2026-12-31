import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/components/buttons/app_secondary_button.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/containers/app_list_row.dart';
import 'package:school_holandes/components/containers/app_profile_header.dart';
import 'package:school_holandes/components/feedback/app_avatar.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/web_pages.dart';
import 'package:school_holandes/features/auth/domain/usecases/logout_use_case.dart';
import 'package:school_holandes/features/parent/domain/entities/parent_overview.dart';
import 'package:school_holandes/features/parent/presentation/screens/profile_args.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.logoutUseCase,
    required this.args,
  });

  final LogoutUseCase logoutUseCase;
  final ProfileArgs args;

  ParentOverview? get _overview => args.overview;

  void _close(BuildContext context) => Navigator.of(context).pop();

  void _openChangePassword(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.changePassword);
  }

  void _openNotifications(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.notificationsPrompt);
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    await logoutUseCase();
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final overview = _overview;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppProfileHeader(
            title: AppStrings.profileTitle,
            initials: overview?.guardianInitials ?? '',
            name: overview?.guardianFullName ?? AppStrings.guardianRole,
            role: AppStrings.guardianRole,
            onBack: () => _close(context),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (overview != null) ...[
                  _buildChildren(overview),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _buildContact(context),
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

  Widget _buildChildren(ParentOverview overview) {
    final students = overview.students;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.myChildren, style: AppTypography.noticeTitle),
          for (var index = 0; index < students.length; index++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.tight),
              child: Row(
                children: [
                  AppAvatar(
                    initials: students[index].initials,
                    background: args.avatarColors[index].background,
                    foreground: args.avatarColors[index].foreground,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${students[index].firstName} '
                          '${students[index].lastName}',
                          style: AppTypography.listTitle,
                        ),
                        Text(
                          students[index].grade,
                          style: AppTypography.studentGrade,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContact(BuildContext context) {
    final email = _overview?.guardianEmail;
    final phone = _overview?.guardianPhone;

    return AppCard(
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
          if (phone != null)
            AppListRow(
              icon: Icons.smartphone_outlined,
              title: AppStrings.phoneLabel,
              subtitle: phone,
            ),
          AppListRow(
            icon: Icons.notifications_none,
            title: AppStrings.notificationsLabel,
            onTap: () => _openNotifications(context),
          ),
          AppListRow(
            icon: Icons.lock_outline,
            title: AppStrings.changePassword,
            onTap: () => _openChangePassword(context),
          ),
          const AppListRow(
            icon: Icons.privacy_tip_outlined,
            title: AppStrings.privacyPolicy,
            onTap: WebPages.openPrivacy,
          ),
          const AppListRow(
            icon: Icons.person_remove_outlined,
            title: AppStrings.deleteAccount,
            onTap: WebPages.openDeleteAccount,
          ),
        ],
      ),
    );
  }
}
