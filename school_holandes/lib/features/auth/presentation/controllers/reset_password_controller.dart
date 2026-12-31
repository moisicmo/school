import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/features/auth/domain/usecases/confirm_password_recovery_use_case.dart';

class ResetPasswordController extends SafeChangeNotifier {
  ResetPasswordController({
    required this._confirmPasswordRecovery,
    required this._token,
  });

  final ConfirmPasswordRecoveryUseCase _confirmPasswordRecovery;
  final String _token;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> submit(String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _confirmPasswordRecovery(token: _token, newPassword: newPassword);
      return true;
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
    if (error.code == ApiErrorCodes.invalidResetToken) {
      return AppStrings.resetLinkExpired;
    }
    if (error.type == ApiErrorType.network) return AppStrings.connectionError;
    return AppStrings.unexpectedError;
  }
}
