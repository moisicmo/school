import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_circle_icon_button.dart';
import 'package:school_holandes/components/containers/app_home_header.dart';
import 'package:school_holandes/components/containers/app_info_banner.dart';
import 'package:school_holandes/components/feedback/app_error_state.dart';
import 'package:school_holandes/components/feedback/app_refreshable.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/features/parent/presentation/controllers/parent_home_controller.dart';
import 'package:school_holandes/features/parent/presentation/widgets/monthly_summary_row.dart';
import 'package:school_holandes/features/parent/presentation/widgets/student_selector.dart';
import 'package:school_holandes/features/parent/presentation/widgets/today_classes_card.dart';

class ParentHomeTab extends StatelessWidget {
  const ParentHomeTab({
    super.key,
    required this.controller,
    required this.onOpenProfile,
    required this.onOpenNotices,
    required this.unreadNotices,
  });

  final ParentHomeController controller;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenNotices;
  final int unreadNotices;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        switch (controller.status) {
          case ViewStatus.loading:
            return const Center(child: CircularProgressIndicator());
          case ViewStatus.failure:
            return Column(
              children: [
                AppHomeHeader(
                  caption: AppStrings.schoolShortName,
                  title: AppStrings.appName,
                  actions: [_buildProfileButton()],
                ),
                Expanded(child: AppErrorState(onRetry: controller.load)),
              ],
            );
          case ViewStatus.success:
            return _buildContent();
        }
      },
    );
  }

  Widget _buildContent() {
    final overview = controller.overview!;
    final student = controller.selectedStudent;
    final day = controller.day;

    return Column(
      children: [
        AppHomeHeader(
          caption: AppStrings.schoolShortName,
          title: AppStrings.greeting(overview.guardianFirstName),
          actions: [
            _buildProfileButton(),
            AppCircleIconButton(
              icon: Icons.notifications_none,
              tooltip: AppStrings.newNotifications(unreadNotices),
              onPressed: onOpenNotices,
              badgeCount: unreadNotices,
            ),
          ],
        ),
        Expanded(
          child: AppRefreshable(
            onRefresh: controller.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),

            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            children: [
              StudentSelector(
                students: overview.students,
                selectedCode: student?.code,
                onSelected: controller.selectStudent,
              ),
              const SizedBox(height: AppSpacing.snug),
              if (controller.isDayLoading)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (student != null && day == null)
                const AppInfoBanner(
                  icon: Icons.info_outline,
                  message: AppStrings.studentDayUnavailable,
                )
              else if (student != null && day != null) ...[
                TodayClassesCard(date: day.date, classes: day.classes),
                const SizedBox(height: AppSpacing.snug),
                Text(
                  AppStrings.thisMonth(student.firstName),
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.snug),
                MonthlySummaryRow(summary: day.summary),
              ],
            ],
          ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileButton() {
    return AppCircleIconButton(
      icon: Icons.person_outline,
      tooltip: AppStrings.myProfile,
      onPressed: onOpenProfile,
    );
  }
}
