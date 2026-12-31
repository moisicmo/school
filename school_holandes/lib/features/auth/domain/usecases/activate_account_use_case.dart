import 'package:school_holandes/features/auth/domain/entities/auth_session.dart';
import 'package:school_holandes/features/auth/domain/repositories/auth_repository.dart';

class ActivateAccountUseCase {
  const ActivateAccountUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call({
    required String activationToken,
    required String email,
    required String phone,
    required String newPassword,
  }) {
    return _repository.activateAccount(
      activationToken: activationToken,
      email: email,
      phone: phone,
      newPassword: newPassword,
    );
  }
}
