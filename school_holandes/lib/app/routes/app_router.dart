import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/app_dependencies.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/features/auth/domain/entities/auth_session.dart';
import 'package:school_holandes/features/auth/presentation/screens/activation_screen.dart';
import 'package:school_holandes/features/auth/presentation/screens/change_password_screen.dart';
import 'package:school_holandes/features/auth/presentation/screens/login_screen.dart';
import 'package:school_holandes/features/auth/presentation/screens/password_recovery_screen.dart';
import 'package:school_holandes/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:school_holandes/features/notices/presentation/screens/notice_detail_args.dart';
import 'package:school_holandes/features/notifications/presentation/screens/notifications_permission_screen.dart';
import 'package:school_holandes/features/notices/presentation/screens/notice_detail_screen.dart';
import 'package:school_holandes/features/parent/presentation/screens/parent_shell_screen.dart';
import 'package:school_holandes/features/parent/presentation/screens/profile_args.dart';
import 'package:school_holandes/features/parent/presentation/screens/profile_screen.dart';
import 'package:school_holandes/features/regent/presentation/screens/regent_shell_screen.dart';
import 'package:school_holandes/features/teacher/presentation/screens/attendance_screen.dart';
import 'package:school_holandes/features/teacher/presentation/screens/class_slot_args.dart';
import 'package:school_holandes/features/teacher/presentation/screens/taken_list_screen.dart';
import 'package:school_holandes/features/teacher/presentation/screens/teacher_profile_screen.dart';
import 'package:school_holandes/features/teacher/presentation/screens/teacher_shell_screen.dart';
import 'package:school_holandes/features/teacher/domain/entities/teacher_profile.dart';

class AppRouter {
  const AppRouter(this._dependencies);

  final AppDependencies _dependencies;

  Route<void> onGenerateRoute(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? AppRoutes.login);
    switch (uri.path) {
      case AppRoutes.home:
        return _page(
          ParentShellScreen(
            getParentOverviewUseCase: _dependencies.getParentOverviewUseCase,
            getStudentDayUseCase: _dependencies.getStudentDayUseCase,
            getNoticesUseCase: _dependencies.getNoticesUseCase,
            markNoticeReadUseCase: _dependencies.markNoticeReadUseCase,
            getCommunicationsUseCase: _dependencies.getCommunicationsUseCase,
            confirmCommunicationUseCase:
                _dependencies.confirmCommunicationUseCase,
            getInterviewsUseCase: _dependencies.getInterviewsUseCase,
            confirmInterviewUseCase: _dependencies.confirmInterviewUseCase,
            requestRescheduleUseCase: _dependencies.requestRescheduleUseCase,
            shouldPromptNotificationsUseCase:
                _dependencies.shouldPromptNotificationsUseCase,
            keepPushRegistrationUpdatedUseCase:
                _dependencies.keepPushRegistrationUpdatedUseCase,
            watchPushMessagesUseCase: _dependencies.watchPushMessagesUseCase,
          ),
          settings,
        );
      case AppRoutes.regentHome:
        return _page(
          RegentShellScreen(
            getControlBoardUseCase: _dependencies.getControlBoardUseCase,
            getActiveLicensesUseCase: _dependencies.getActiveLicensesUseCase,
            searchStudentsUseCase: _dependencies.searchStudentsUseCase,
            registerLicenseUseCase: _dependencies.registerLicenseUseCase,
            convertAbsencesUseCase: _dependencies.convertAbsencesUseCase,
            logoutUseCase: _dependencies.logoutUseCase,
          ),
          settings,
        );
      case AppRoutes.teacherHome:
        return _page(
          TeacherShellScreen(
            getClassesUseCase: _dependencies.getClassesUseCase,
            getClassStudentsUseCase: _dependencies.getClassStudentsUseCase,
            registerMissingTaskUseCase: _dependencies.registerMissingTaskUseCase,
            getTeacherProfileUseCase: _dependencies.getTeacherProfileUseCase,
          ),
          settings,
        );
      case AppRoutes.teacherAttendance:
        return _page(
          AttendanceScreen(
            getRosterUseCase: _dependencies.getRosterUseCase,
            submitAttendanceUseCase: _dependencies.submitAttendanceUseCase,
            args: settings.arguments! as ClassSlotArgs,
          ),
          settings,
        );
      case AppRoutes.teacherTakenList:
        return _page(
          TakenListScreen(
            getTakenListUseCase: _dependencies.getTakenListUseCase,
            correctRecordUseCase: _dependencies.correctRecordUseCase,
            args: settings.arguments! as ClassSlotArgs,
          ),
          settings,
        );
      case AppRoutes.teacherProfile:
        return _page(
          TeacherProfileScreen(
            logoutUseCase: _dependencies.logoutUseCase,
            profile: settings.arguments! as TeacherProfile,
          ),
          settings,
        );
      case AppRoutes.notificationsPrompt:
        return _page(
          NotificationsPermissionScreen(
            enableNotificationsUseCase: _dependencies.enableNotificationsUseCase,
            skipNotificationsUseCase: _dependencies.skipNotificationsUseCase,
          ),
          settings,
        );
      case AppRoutes.activation:
        return _page(
          ActivationScreen(
            activateAccountUseCase: _dependencies.activateAccountUseCase,
            session: settings.arguments! as AuthSession,
          ),
          settings,
        );
      case AppRoutes.resetPassword:
        return _page(
          ResetPasswordScreen(
            confirmPasswordRecoveryUseCase:
                _dependencies.confirmPasswordRecoveryUseCase,
            token: uri.queryParameters[AppRoutes.resetTokenParam] ?? '',
          ),
          settings,
        );
      case AppRoutes.passwordRecovery:
        return _page(
          PasswordRecoveryScreen(
            requestPasswordRecoveryUseCase:
                _dependencies.requestPasswordRecoveryUseCase,
          ),
          settings,
        );
      case AppRoutes.changePassword:
        return _page(
          ChangePasswordScreen(
            changePasswordUseCase: _dependencies.changePasswordUseCase,
          ),
          settings,
        );
      case AppRoutes.profile:
        return _page(
          ProfileScreen(
            logoutUseCase: _dependencies.logoutUseCase,
            args: settings.arguments! as ProfileArgs,
          ),
          settings,
        );
      case AppRoutes.noticeDetail:
        return _page(
          NoticeDetailScreen(
            getNoticeDetailUseCase: _dependencies.getNoticeDetailUseCase,
            args: settings.arguments! as NoticeDetailArgs,
          ),
          settings,
        );
      case AppRoutes.login:
      default:
        return _page(
          LoginScreen(loginUseCase: _dependencies.loginUseCase),
          settings,
        );
    }
  }

  MaterialPageRoute<void> _page(Widget child, RouteSettings settings) {
    return MaterialPageRoute<void>(builder: (_) => child, settings: settings);
  }
}
