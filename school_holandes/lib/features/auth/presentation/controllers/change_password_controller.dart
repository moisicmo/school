import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/features/auth/domain/usecases/change_password_use_case.dart';

class ChangePasswordController extends SafeChangeNotifier {
  ChangePasswordController({required this._changePasswordUseCase});

  final ChangePasswordUseCase _changePasswordUseCase;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> submit({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _changePasswordUseCase(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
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
    switch (error.code) {
      case ApiErrorCodes.wrongCurrentPassword:
        return AppStrings.wrongCurrentPassword;
      case ApiErrorCodes.repeatedPassword:
        return AppStrings.repeatedPassword;
    }
    if (error.type == ApiErrorType.network) return AppStrings.connectionError;
    return AppStrings.unexpectedError;
  }
}
