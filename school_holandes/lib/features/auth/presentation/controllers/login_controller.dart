import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/features/auth/domain/entities/auth_session.dart';
import 'package:school_holandes/features/auth/domain/entities/device_limit_exception.dart';
import 'package:school_holandes/features/auth/domain/entities/open_session.dart';
import 'package:school_holandes/features/auth/domain/entities/user_role.dart';
import 'package:school_holandes/features/auth/domain/usecases/login_use_case.dart';

class LoginController extends SafeChangeNotifier {
  LoginController({required this._loginUseCase});

  final LoginUseCase _loginUseCase;

  bool _isLoading = false;
  String? _errorMessage;
  AuthSession? _activationSession;
  List<UserRole> _roles = const [];
  List<OpenSession> _openSessions = const [];

  AuthSession? get activationSession => _activationSession;
  List<UserRole> get roles => _roles;
  List<OpenSession> get openSessions => _openSessions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> submit({
    required String username,
    required String password,
    String? closeSessionId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _activationSession = null;
    _openSessions = const [];
    notifyListeners();

    try {
      final session = await _loginUseCase(
        username: username.trim(),
        password: password,
        closeSessionId: closeSessionId,
      );
      if (session.requiresActivation) {
        _activationSession = session;
        return false;
      }
      _roles = session.user?.roles ?? const [];
      return true;
    } on DeviceLimitException catch (error) {
      _openSessions = error.sessions;
      if (_openSessions.isEmpty) {
        _errorMessage = AppStrings.deviceLimitReached;
      }
      return false;
    } on ApiException catch (error) {
      _errorMessage = _messageFor(error);
      return false;
    } catch (_) {
      _errorMessage = AppStrings.unexpectedError;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _messageFor(ApiException error) {
    switch (error.code) {
      case ApiErrorCodes.invalidCredentials:
        return AppStrings.invalidCredentials;
      case ApiErrorCodes.inactiveAccount:
        return AppStrings.inactiveAccount;
      case ApiErrorCodes.deviceLimit:
        return AppStrings.deviceLimitReached;
      case ApiErrorCodes.ipBlocked:
        return AppStrings.ipBlocked;
    }

    switch (error.type) {
      case ApiErrorType.network:
        return AppStrings.connectionError;
      case ApiErrorType.unauthorized:
        return AppStrings.invalidCredentials;
      case ApiErrorType.rateLimited:
        return AppStrings.ipBlocked;
      case ApiErrorType.forbidden:
      case ApiErrorType.notFound:
      case ApiErrorType.conflict:
      case ApiErrorType.server:
      case ApiErrorType.unknown:
        return AppStrings.unexpectedError;
    }
  }
}
