import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/components/feedback/app_empty_state.dart';
import 'package:school_holandes/components/navigation/app_bottom_nav.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/notifications/push_message.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/features/communications/domain/usecases/confirm_communication_use_case.dart';
import 'package:school_holandes/features/communications/domain/usecases/get_communications_use_case.dart';
import 'package:school_holandes/features/communications/presentation/controllers/communications_controller.dart';
import 'package:school_holandes/features/communications/presentation/screens/communications_tab.dart';
import 'package:school_holandes/features/interviews/domain/usecases/confirm_interview_use_case.dart';
import 'package:school_holandes/features/interviews/domain/usecases/get_interviews_use_case.dart';
import 'package:school_holandes/features/interviews/domain/usecases/request_reschedule_use_case.dart';
import 'package:school_holandes/features/interviews/presentation/controllers/interviews_controller.dart';
import 'package:school_holandes/features/interviews/presentation/screens/interviews_tab.dart';
import 'package:school_holandes/features/notices/domain/entities/notice.dart';
import 'package:school_holandes/features/notices/domain/usecases/get_notices_use_case.dart';
import 'package:school_holandes/features/notices/domain/usecases/mark_notice_read_use_case.dart';
import 'package:school_holandes/features/notices/presentation/controllers/notices_controller.dart';
import 'package:school_holandes/features/notices/presentation/screens/notice_detail_args.dart';
import 'package:school_holandes/features/notices/presentation/screens/notices_tab.dart';
import 'package:school_holandes/features/notifications/domain/usecases/keep_push_registration_updated_use_case.dart';
import 'package:school_holandes/features/notifications/domain/usecases/should_prompt_notifications_use_case.dart';
import 'package:school_holandes/features/notifications/domain/usecases/watch_push_messages_use_case.dart';
import 'package:school_holandes/features/parent/domain/entities/student.dart';
import 'package:school_holandes/features/parent/domain/usecases/get_parent_overview_use_case.dart';
import 'package:school_holandes/features/parent/domain/usecases/get_student_day_use_case.dart';
import 'package:school_holandes/features/parent/presentation/controllers/parent_home_controller.dart';
import 'package:school_holandes/features/parent/presentation/screens/parent_home_tab.dart';
import 'package:school_holandes/features/parent/presentation/screens/profile_args.dart';

class ParentShellScreen extends StatefulWidget {
  const ParentShellScreen({
    super.key,
    required this.getParentOverviewUseCase,
    required this.getStudentDayUseCase,
    required this.getNoticesUseCase,
    required this.markNoticeReadUseCase,
    required this.getCommunicationsUseCase,
    required this.confirmCommunicationUseCase,
    required this.getInterviewsUseCase,
    required this.confirmInterviewUseCase,
    required this.requestRescheduleUseCase,
    required this.shouldPromptNotificationsUseCase,
    required this.keepPushRegistrationUpdatedUseCase,
    required this.watchPushMessagesUseCase,
  });

  final GetParentOverviewUseCase getParentOverviewUseCase;
  final GetStudentDayUseCase getStudentDayUseCase;
  final GetNoticesUseCase getNoticesUseCase;
  final MarkNoticeReadUseCase markNoticeReadUseCase;
  final GetCommunicationsUseCase getCommunicationsUseCase;
  final ConfirmCommunicationUseCase confirmCommunicationUseCase;
  final GetInterviewsUseCase getInterviewsUseCase;
  final ConfirmInterviewUseCase confirmInterviewUseCase;
  final RequestRescheduleUseCase requestRescheduleUseCase;
  final ShouldPromptNotificationsUseCase shouldPromptNotificationsUseCase;
  final KeepPushRegistrationUpdatedUseCase keepPushRegistrationUpdatedUseCase;
  final WatchPushMessagesUseCase watchPushMessagesUseCase;

  @override
  State<ParentShellScreen> createState() => _ParentShellScreenState();
}

class _ParentShellScreenState extends State<ParentShellScreen> {
  static const _homeIndex = 0;
  static const _noticesIndex = 1;
  static const _communicationsIndex = 2;
  static const _interviewsIndex = 3;

  late final ParentHomeController _controller;
  late final NoticesController _noticesController;
  late final CommunicationsController _communicationsController;
  late final InterviewsController _interviewsController;
  int _selectedIndex = _homeIndex;
  StreamSubscription<void>? _registrationSubscription;
  StreamSubscription<PushMessage>? _messagesSubscription;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _controller = ParentHomeController(
      getParentOverview: widget.getParentOverviewUseCase,
      getStudentDay: widget.getStudentDayUseCase,
    )..load();
    _noticesController = NoticesController(
      getNotices: widget.getNoticesUseCase,
      markNoticeRead: widget.markNoticeReadUseCase,
    )..load();
    _communicationsController = CommunicationsController(
      getCommunications: widget.getCommunicationsUseCase,
      confirmCommunication: widget.confirmCommunicationUseCase,
    )..load();
    _interviewsController = InterviewsController(
      getInterviews: widget.getInterviewsUseCase,
      confirmInterview: widget.confirmInterviewUseCase,
      requestReschedule: widget.requestRescheduleUseCase,
    )..load();
    _lifecycleListener = AppLifecycleListener(onResume: _refreshAll);
    _promptNotificationsIfNeeded();
    _registrationSubscription = widget.keepPushRegistrationUpdatedUseCase()
        .listen((_) {});
    _messagesSubscription = widget.watchPushMessagesUseCase().listen(
      _showPushMessage,
    );
  }

  Future<void> _promptNotificationsIfNeeded() async {
    final shouldPrompt = await widget.shouldPromptNotificationsUseCase();
    if (!shouldPrompt || !mounted) return;
    await Navigator.of(context).pushNamed(AppRoutes.notificationsPrompt);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _registrationSubscription?.cancel();
    _messagesSubscription?.cancel();
    _controller.dispose();
    _noticesController.dispose();
    _communicationsController.dispose();
    _interviewsController.dispose();
    super.dispose();
  }

  void _refreshAll() {
    _controller.refresh();
    _noticesController.refresh();
    _communicationsController.refresh();
    _interviewsController.refresh();
  }

  void _showPushMessage(PushMessage message) {
    if (!mounted) return;
    _refreshAll();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(message.title), Text(message.body)],
        ),
      ),
    );
  }

  void _openNotice(Notice notice) {
    _noticesController.markAsRead(notice);
    if (!notice.hasDetail) return;

    final student = _noticesController.studentFor(notice.studentCode);
    if (student == null) return;

    Navigator.of(context).pushNamed(
      AppRoutes.noticeDetail,
      arguments: NoticeDetailArgs(
        noticeId: notice.id,
        student: student,
        avatarColors: _noticesController.avatarColorsFor(notice.studentCode),
      ),
    );
  }

  void _select(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openProfile() {
    final overview = _controller.overview;

    Navigator.of(context).pushNamed(
      AppRoutes.profile,
      arguments: ProfileArgs(
        overview: overview,
        avatarColors: [
          for (final student in overview?.students ?? const <Student>[])
            _noticesController.avatarColorsFor(student.code),
        ],
      ),
    );
  }

  int _noticesBadge(int fallback) {
    final loaded = _noticesController.status == ViewStatus.success;
    return loaded ? _noticesController.unreadCount : fallback;
  }

  List<AppNavItem> _navItems() {
    final unread = _controller.overview?.unread;
    return [
      const AppNavItem(icon: Icons.home_outlined, label: AppStrings.navHome),
      AppNavItem(
        icon: Icons.notifications_none,
        label: AppStrings.navNotices,
        badgeCount: _noticesBadge(unread?.notices ?? 0),
      ),
      AppNavItem(
        icon: Icons.mail_outline,
        label: AppStrings.navCommunications,
        badgeCount: _communicationsController.pendingCount,
      ),
      AppNavItem(
        icon: Icons.event_outlined,
        label: AppStrings.navInterviews,
        badgeCount: _interviewsController.pendingCount,
      ),
    ];
  }

  Widget _page() {
    if (_selectedIndex == _homeIndex) {
      return ListenableBuilder(
        listenable: _noticesController,
        builder: (context, _) => ParentHomeTab(
          controller: _controller,
          onOpenProfile: _openProfile,
          onOpenNotices: () => _select(_noticesIndex),
          unreadNotices: _noticesBadge(
            _controller.overview?.unread.notices ?? 0,
          ),
        ),
      );
    }
    if (_selectedIndex == _noticesIndex) {
      return NoticesTab(
        controller: _noticesController,
        onOpenNotice: _openNotice,
      );
    }
    if (_selectedIndex == _communicationsIndex) {
      return CommunicationsTab(
        controller: _communicationsController,
        avatarColorsFor: _noticesController.avatarColorsFor,
      );
    }
    if (_selectedIndex == _interviewsIndex) {
      return InterviewsTab(controller: _interviewsController);
    }
    return const AppEmptyState(
      icon: Icons.hourglass_empty,
      message: AppStrings.comingSoon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _page(),
      bottomNavigationBar: ListenableBuilder(
        listenable: Listenable.merge([
          _controller,
          _noticesController,
          _communicationsController,
          _interviewsController,
        ]),
        builder: (context, _) => AppBottomNav(
          items: _navItems(),
          selectedIndex: _selectedIndex,
          onSelected: _select,
        ),
      ),
    );
  }
}
