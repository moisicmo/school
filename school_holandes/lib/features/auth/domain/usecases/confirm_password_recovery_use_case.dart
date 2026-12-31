import 'package:school_holandes/features/auth/domain/repositories/auth_repository.dart';

class ConfirmPasswordRecoveryUseCase {
  const ConfirmPasswordRecoveryUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String token, required String newPassword}) {
    return _repository.confirmPasswordRecovery(
      token: token,
      newPassword: newPassword,
    );
  }
}
