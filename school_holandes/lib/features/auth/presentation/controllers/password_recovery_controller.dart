import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/features/auth/domain/usecases/request_password_recovery_use_case.dart';

class PasswordRecoveryController extends SafeChangeNotifier {
  PasswordRecoveryController({required this._requestRecovery});

  final RequestPasswordRecoveryUseCase _requestRecovery;

  bool _isLoading = false;
  bool _isSent = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isSent => _isSent;
  String? get errorMessage => _errorMessage;

  Future<void> submit(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _requestRecovery(email.trim());
      _isSent = true;
    } on ApiException catch (error) {
      _errorMessage = _messageFor(error);
    } catch (_) {
      _errorMessage = AppStrings.unexpectedError;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _messageFor(ApiException error) {
    switch (error.type) {
      case ApiErrorType.network:
        return AppStrings.connectionError;
      case ApiErrorType.rateLimited:
        return AppStrings.tooManyRequests;
      case ApiErrorType.unauthorized:
      case ApiErrorType.forbidden:
      case ApiErrorType.notFound:
      case ApiErrorType.conflict:
      case ApiErrorType.server:
      case ApiErrorType.unknown:
        return AppStrings.unexpectedError;
    }
  }
}
