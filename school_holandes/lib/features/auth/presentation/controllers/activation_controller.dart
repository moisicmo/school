import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/features/auth/domain/entities/user_role.dart';
import 'package:school_holandes/features/auth/domain/usecases/activate_account_use_case.dart';

class ActivationController extends SafeChangeNotifier {
  ActivationController({
    required this._activateAccount,
    required this._activationToken,
  });

  final ActivateAccountUseCase _activateAccount;
  final String _activationToken;

  bool _isLoading = false;
  String? _errorMessage;
  List<UserRole> _roles = const [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<UserRole> get roles => _roles;

  Future<bool> submit({
    required String email,
    required String phone,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final session = await _activateAccount(
        activationToken: _activationToken,
        email: email.trim(),
        phone: phone.trim(),
        newPassword: newPassword,
      );
      _roles = session.user?.roles ?? const [];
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
      case ApiErrorCodes.emailInUse:
        return AppStrings.emailInUse;
      case ApiErrorCodes.alreadyActive:
        return AppStrings.alreadyActive;
      case ApiErrorCodes.deviceLimit:
        return AppStrings.deviceLimitReached;
    }

    switch (error.type) {
      case ApiErrorType.network:
        return AppStrings.connectionError;
      case ApiErrorType.unauthorized:
        return AppStrings.activationExpired;
      case ApiErrorType.rateLimited:
        return AppStrings.tooManyRequests;
      case ApiErrorType.forbidden:
      case ApiErrorType.notFound:
      case ApiErrorType.conflict:
      case ApiErrorType.server:
      case ApiErrorType.unknown:
        return AppStrings.unexpectedError;
    }
  }
}
