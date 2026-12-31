import 'package:school_holandes/core/config/app_config.dart';
import 'package:school_holandes/core/constants/storage_keys.dart';
import 'package:school_holandes/core/device/device_info.dart';
import 'package:school_holandes/core/device/platform_device_info_provider.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/core/network/session_expired_notifier.dart';
import 'package:school_holandes/core/notifications/fake_push_messaging_service.dart';
import 'package:school_holandes/core/notifications/push_messaging_service.dart';
import 'package:school_holandes/core/storage/flags_storage.dart';
import 'package:school_holandes/core/storage/secure_flags_storage.dart';
import 'package:school_holandes/core/storage/secure_token_storage.dart';
import 'package:school_holandes/core/storage/token_storage.dart';
import 'package:school_holandes/features/app_update/data/datasources/app_version_remote_data_source.dart';
import 'package:school_holandes/features/app_update/data/datasources/web_app_version_remote_data_source.dart';
import 'package:school_holandes/features/app_update/data/repositories/app_update_repository_impl.dart';
import 'package:school_holandes/features/app_update/domain/usecases/check_required_update_use_case.dart';
import 'package:school_holandes/features/auth/data/datasources/api_auth_remote_data_source.dart';
import 'package:school_holandes/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:school_holandes/features/auth/data/datasources/fake_auth_remote_data_source.dart';
import 'package:school_holandes/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:school_holandes/features/auth/domain/usecases/activate_account_use_case.dart';
import 'package:school_holandes/features/auth/domain/usecases/change_password_use_case.dart';
import 'package:school_holandes/features/auth/domain/usecases/confirm_password_recovery_use_case.dart';
import 'package:school_holandes/features/auth/domain/usecases/has_session_use_case.dart';
import 'package:school_holandes/features/auth/domain/usecases/is_regent_session_use_case.dart';
import 'package:school_holandes/features/auth/domain/usecases/is_teacher_session_use_case.dart';
import 'package:school_holandes/features/auth/domain/usecases/login_use_case.dart';
import 'package:school_holandes/features/auth/domain/usecases/logout_use_case.dart';
import 'package:school_holandes/features/auth/domain/usecases/request_password_recovery_use_case.dart';
import 'package:school_holandes/features/communications/data/datasources/api_communications_remote_data_source.dart';
import 'package:school_holandes/features/communications/data/datasources/communications_remote_data_source.dart';
import 'package:school_holandes/features/communications/data/datasources/fake_communications_remote_data_source.dart';
import 'package:school_holandes/features/communications/data/repositories/communications_repository_impl.dart';
import 'package:school_holandes/features/communications/domain/usecases/confirm_communication_use_case.dart';
import 'package:school_holandes/features/communications/domain/usecases/get_communications_use_case.dart';
import 'package:school_holandes/features/interviews/data/datasources/api_interviews_remote_data_source.dart';
import 'package:school_holandes/features/interviews/data/datasources/fake_interviews_remote_data_source.dart';
import 'package:school_holandes/features/interviews/data/datasources/interviews_remote_data_source.dart';
import 'package:school_holandes/features/interviews/data/repositories/interviews_repository_impl.dart';
import 'package:school_holandes/features/interviews/domain/usecases/confirm_interview_use_case.dart';
import 'package:school_holandes/features/interviews/domain/usecases/get_interviews_use_case.dart';
import 'package:school_holandes/features/interviews/domain/usecases/request_reschedule_use_case.dart';
import 'package:school_holandes/features/notices/data/datasources/api_notice_detail_remote_data_source.dart';
import 'package:school_holandes/features/notices/data/datasources/api_notices_remote_data_source.dart';
import 'package:school_holandes/features/notices/data/datasources/fake_notice_detail_remote_data_source.dart';
import 'package:school_holandes/features/notices/data/datasources/fake_notices_remote_data_source.dart';
import 'package:school_holandes/features/notices/data/datasources/notice_detail_remote_data_source.dart';
import 'package:school_holandes/features/notices/data/datasources/notices_remote_data_source.dart';
import 'package:school_holandes/features/notices/data/repositories/notices_repository_impl.dart';
import 'package:school_holandes/features/notices/domain/usecases/get_notice_detail_use_case.dart';
import 'package:school_holandes/features/notices/domain/usecases/get_notices_use_case.dart';
import 'package:school_holandes/features/notices/domain/usecases/mark_notice_read_use_case.dart';
import 'package:school_holandes/features/notifications/data/datasources/api_notifications_remote_data_source.dart';
import 'package:school_holandes/features/notifications/data/datasources/fake_notifications_remote_data_source.dart';
import 'package:school_holandes/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:school_holandes/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:school_holandes/features/notifications/domain/usecases/enable_notifications_use_case.dart';
import 'package:school_holandes/features/notifications/domain/usecases/keep_push_registration_updated_use_case.dart';
import 'package:school_holandes/features/notifications/domain/usecases/should_prompt_notifications_use_case.dart';
import 'package:school_holandes/features/notifications/domain/usecases/skip_notifications_use_case.dart';
import 'package:school_holandes/features/notifications/domain/usecases/watch_push_messages_use_case.dart';
import 'package:school_holandes/features/parent/data/datasources/api_parent_overview_remote_data_source.dart';
import 'package:school_holandes/features/parent/data/datasources/api_student_day_remote_data_source.dart';
import 'package:school_holandes/features/parent/data/datasources/fake_parent_overview_remote_data_source.dart';
import 'package:school_holandes/features/parent/data/datasources/fake_student_day_remote_data_source.dart';
import 'package:school_holandes/features/parent/data/datasources/parent_overview_remote_data_source.dart';
import 'package:school_holandes/features/parent/data/datasources/student_day_remote_data_source.dart';
import 'package:school_holandes/features/parent/data/repositories/parent_repository_impl.dart';
import 'package:school_holandes/features/parent/domain/usecases/get_parent_overview_use_case.dart';
import 'package:school_holandes/features/parent/domain/usecases/get_student_day_use_case.dart';
import 'package:school_holandes/features/regent/data/datasources/api_regent_remote_data_source.dart';
import 'package:school_holandes/features/regent/data/datasources/fake_regent_remote_data_source.dart';
import 'package:school_holandes/features/regent/data/datasources/regent_remote_data_source.dart';
import 'package:school_holandes/features/regent/data/repositories/regent_repository_impl.dart';
import 'package:school_holandes/features/regent/domain/usecases/convert_absences_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/get_active_licenses_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/get_control_board_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/register_license_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/search_students_use_case.dart';
import 'package:school_holandes/features/teacher/data/datasources/api_teacher_remote_data_source.dart';
import 'package:school_holandes/features/teacher/data/datasources/fake_teacher_remote_data_source.dart';
import 'package:school_holandes/features/teacher/data/datasources/teacher_remote_data_source.dart';
import 'package:school_holandes/features/teacher/data/repositories/teacher_repository_impl.dart';
import 'package:school_holandes/features/teacher/domain/usecases/correct_record_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_class_students_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_classes_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_roster_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_taken_list_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_teacher_profile_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/register_missing_task_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/submit_attendance_use_case.dart';

class AppDependencies {
  const AppDependencies({
    required this.checkRequiredUpdateUseCase,
    required this.tokenStorage,
    required this.apiClient,
    required this.sessionExpired,
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.hasSessionUseCase,
    required this.isTeacherSessionUseCase,
    required this.isRegentSessionUseCase,
    required this.getControlBoardUseCase,
    required this.getActiveLicensesUseCase,
    required this.searchStudentsUseCase,
    required this.registerLicenseUseCase,
    required this.convertAbsencesUseCase,
    required this.changePasswordUseCase,
    required this.confirmPasswordRecoveryUseCase,
    required this.activateAccountUseCase,
    required this.requestPasswordRecoveryUseCase,
    required this.getParentOverviewUseCase,
    required this.getStudentDayUseCase,
    required this.getNoticesUseCase,
    required this.getNoticeDetailUseCase,
    required this.markNoticeReadUseCase,
    required this.getCommunicationsUseCase,
    required this.confirmCommunicationUseCase,
    required this.getInterviewsUseCase,
    required this.confirmInterviewUseCase,
    required this.requestRescheduleUseCase,
    required this.shouldPromptNotificationsUseCase,
    required this.enableNotificationsUseCase,
    required this.skipNotificationsUseCase,
    required this.keepPushRegistrationUpdatedUseCase,
    required this.watchPushMessagesUseCase,
    required this.getClassesUseCase,
    required this.getRosterUseCase,
    required this.submitAttendanceUseCase,
    required this.getTakenListUseCase,
    required this.correctRecordUseCase,
    required this.getClassStudentsUseCase,
    required this.registerMissingTaskUseCase,
    required this.getTeacherProfileUseCase,
  });

  factory AppDependencies.create({
    TokenStorage? tokenStorage,
    FlagsStorage? flagsStorage,
    PushMessagingService? pushService,
    AppVersionRemoteDataSource? versionDataSource,
  }) {
    final storage = tokenStorage ?? SecureTokenStorage();
    final flags = flagsStorage ?? SecureFlagsStorage();
    final sessionExpired = SessionExpiredNotifier();
    final apiClient = ApiClient(
      tokenStorage: storage,
      onSessionExpired: () async {
        await flags.write(StorageKeys.teacherSession, value: false);
        await flags.write(StorageKeys.regentSession, value: false);
        sessionExpired.expire();
      },
    );
    const DeviceInfoProvider deviceInfoProvider = PlatformDeviceInfoProvider();

    final AuthRemoteDataSource authDataSource = AppConfig.useFakeAuth
        ? const FakeAuthRemoteDataSource()
        : ApiAuthRemoteDataSource(apiClient);
    final authRepository = AuthRepositoryImpl(
      remoteDataSource: authDataSource,
      flagsStorage: flags,
      tokenStorage: storage,
      deviceInfoProvider: deviceInfoProvider,
    );

    final ParentOverviewRemoteDataSource overviewDataSource =
        AppConfig.useFakeBackend
        ? const FakeParentOverviewRemoteDataSource()
        : ApiParentOverviewRemoteDataSource(apiClient);
    final StudentDayRemoteDataSource studentDayDataSource =
        AppConfig.useFakeBackend
        ? const FakeStudentDayRemoteDataSource()
        : const ApiStudentDayRemoteDataSource();
    final parentRepository = ParentRepositoryImpl(
      overviewDataSource: overviewDataSource,
      studentDayDataSource: studentDayDataSource,
    );

    final NoticesRemoteDataSource noticesDataSource = AppConfig.useFakeBackend
        ? FakeNoticesRemoteDataSource()
        : ApiNoticesRemoteDataSource(apiClient);
    final NoticeDetailRemoteDataSource noticeDetailDataSource =
        AppConfig.useFakeBackend
        ? const FakeNoticeDetailRemoteDataSource()
        : ApiNoticeDetailRemoteDataSource(apiClient);
    final noticesRepository = NoticesRepositoryImpl(
      noticesDataSource: noticesDataSource,
      detailDataSource: noticeDetailDataSource,
    );

    final CommunicationsRemoteDataSource communicationsDataSource =
        AppConfig.useFakeBackend
        ? FakeCommunicationsRemoteDataSource()
        : ApiCommunicationsRemoteDataSource(apiClient);
    final communicationsRepository = CommunicationsRepositoryImpl(
      communicationsDataSource,
    );

    final InterviewsRemoteDataSource interviewsDataSource =
        AppConfig.useFakeBackend
        ? FakeInterviewsRemoteDataSource()
        : ApiInterviewsRemoteDataSource(apiClient);
    final interviewsRepository = InterviewsRepositoryImpl(interviewsDataSource);

    final NotificationsRemoteDataSource notificationsDataSource =
        AppConfig.useFakeAuth
        ? const FakeNotificationsRemoteDataSource()
        : ApiNotificationsRemoteDataSource(apiClient);
    final push = pushService ?? const FakePushMessagingService();
    final notificationsRepository = NotificationsRepositoryImpl(
      remoteDataSource: notificationsDataSource,
      pushService: push,
      flagsStorage: flags,
      deviceInfoProvider: deviceInfoProvider,
    );

    final TeacherRemoteDataSource teacherDataSource = AppConfig.useFakeBackend
        ? FakeTeacherRemoteDataSource()
        : ApiTeacherRemoteDataSource(apiClient);
    final teacherRepository = TeacherRepositoryImpl(teacherDataSource);

    final RegentRemoteDataSource regentDataSource = AppConfig.useFakeBackend
        ? FakeRegentRemoteDataSource()
        : ApiRegentRemoteDataSource(apiClient);
    final regentRepository = RegentRepositoryImpl(regentDataSource);

    final appUpdateRepository = AppUpdateRepositoryImpl(
      versionDataSource ?? const WebAppVersionRemoteDataSource(),
    );

    return AppDependencies(
      checkRequiredUpdateUseCase: CheckRequiredUpdateUseCase(
        appUpdateRepository,
        AppConfig.appVersion,
      ),
      tokenStorage: storage,
      apiClient: apiClient,
      sessionExpired: sessionExpired,
      loginUseCase: LoginUseCase(authRepository),
      logoutUseCase: LogoutUseCase(authRepository),
      hasSessionUseCase: HasSessionUseCase(authRepository),
      isTeacherSessionUseCase: IsTeacherSessionUseCase(authRepository),
      isRegentSessionUseCase: IsRegentSessionUseCase(authRepository),
      getControlBoardUseCase: GetControlBoardUseCase(regentRepository),
      getActiveLicensesUseCase: GetActiveLicensesUseCase(regentRepository),
      searchStudentsUseCase: SearchStudentsUseCase(regentRepository),
      registerLicenseUseCase: RegisterLicenseUseCase(regentRepository),
      convertAbsencesUseCase: ConvertAbsencesUseCase(regentRepository),
      changePasswordUseCase: ChangePasswordUseCase(authRepository),
      confirmPasswordRecoveryUseCase: ConfirmPasswordRecoveryUseCase(
        authRepository,
      ),
      activateAccountUseCase: ActivateAccountUseCase(authRepository),
      requestPasswordRecoveryUseCase: RequestPasswordRecoveryUseCase(
        authRepository,
      ),
      getParentOverviewUseCase: GetParentOverviewUseCase(parentRepository),
      getStudentDayUseCase: GetStudentDayUseCase(parentRepository),
      getNoticesUseCase: GetNoticesUseCase(noticesRepository),
      getNoticeDetailUseCase: GetNoticeDetailUseCase(noticesRepository),
      markNoticeReadUseCase: MarkNoticeReadUseCase(noticesRepository),
      getCommunicationsUseCase: GetCommunicationsUseCase(
        communicationsRepository,
      ),
      confirmCommunicationUseCase: ConfirmCommunicationUseCase(
        communicationsRepository,
      ),
      getInterviewsUseCase: GetInterviewsUseCase(interviewsRepository),
      confirmInterviewUseCase: ConfirmInterviewUseCase(interviewsRepository),
      requestRescheduleUseCase: RequestRescheduleUseCase(interviewsRepository),
      shouldPromptNotificationsUseCase: ShouldPromptNotificationsUseCase(
        notificationsRepository,
      ),
      enableNotificationsUseCase: EnableNotificationsUseCase(
        notificationsRepository,
      ),
      getClassesUseCase: GetClassesUseCase(teacherRepository),
      getRosterUseCase: GetRosterUseCase(teacherRepository),
      submitAttendanceUseCase: SubmitAttendanceUseCase(teacherRepository),
      getTakenListUseCase: GetTakenListUseCase(teacherRepository),
      correctRecordUseCase: CorrectRecordUseCase(teacherRepository),
      getClassStudentsUseCase: GetClassStudentsUseCase(teacherRepository),
      registerMissingTaskUseCase: RegisterMissingTaskUseCase(teacherRepository),
      getTeacherProfileUseCase: GetTeacherProfileUseCase(teacherRepository),
      keepPushRegistrationUpdatedUseCase: KeepPushRegistrationUpdatedUseCase(
        notificationsRepository,
      ),
      watchPushMessagesUseCase: WatchPushMessagesUseCase(
        notificationsRepository,
      ),
      skipNotificationsUseCase: SkipNotificationsUseCase(
        notificationsRepository,
      ),
    );
  }

  final CheckRequiredUpdateUseCase checkRequiredUpdateUseCase;
  final TokenStorage tokenStorage;
  final ApiClient apiClient;
  final SessionExpiredNotifier sessionExpired;
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final HasSessionUseCase hasSessionUseCase;
  final IsTeacherSessionUseCase isTeacherSessionUseCase;
  final IsRegentSessionUseCase isRegentSessionUseCase;
  final GetControlBoardUseCase getControlBoardUseCase;
  final GetActiveLicensesUseCase getActiveLicensesUseCase;
  final SearchStudentsUseCase searchStudentsUseCase;
  final RegisterLicenseUseCase registerLicenseUseCase;
  final ConvertAbsencesUseCase convertAbsencesUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final ConfirmPasswordRecoveryUseCase confirmPasswordRecoveryUseCase;
  final ActivateAccountUseCase activateAccountUseCase;
  final RequestPasswordRecoveryUseCase requestPasswordRecoveryUseCase;
  final GetParentOverviewUseCase getParentOverviewUseCase;
  final GetStudentDayUseCase getStudentDayUseCase;
  final GetNoticesUseCase getNoticesUseCase;
  final GetNoticeDetailUseCase getNoticeDetailUseCase;
  final MarkNoticeReadUseCase markNoticeReadUseCase;
  final GetCommunicationsUseCase getCommunicationsUseCase;
  final ConfirmCommunicationUseCase confirmCommunicationUseCase;
  final GetInterviewsUseCase getInterviewsUseCase;
  final ConfirmInterviewUseCase confirmInterviewUseCase;
  final RequestRescheduleUseCase requestRescheduleUseCase;
  final ShouldPromptNotificationsUseCase shouldPromptNotificationsUseCase;
  final EnableNotificationsUseCase enableNotificationsUseCase;
  final SkipNotificationsUseCase skipNotificationsUseCase;
  final KeepPushRegistrationUpdatedUseCase keepPushRegistrationUpdatedUseCase;
  final WatchPushMessagesUseCase watchPushMessagesUseCase;
  final GetClassesUseCase getClassesUseCase;
  final GetRosterUseCase getRosterUseCase;
  final SubmitAttendanceUseCase submitAttendanceUseCase;
  final GetTakenListUseCase getTakenListUseCase;
  final CorrectRecordUseCase correctRecordUseCase;
  final GetClassStudentsUseCase getClassStudentsUseCase;
  final RegisterMissingTaskUseCase registerMissingTaskUseCase;
  final GetTeacherProfileUseCase getTeacherProfileUseCase;
}
