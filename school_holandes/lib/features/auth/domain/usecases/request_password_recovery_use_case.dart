import 'package:school_holandes/features/auth/domain/repositories/auth_repository.dart';

class RequestPasswordRecoveryUseCase {
  const RequestPasswordRecoveryUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call(String email) => _repository.requestPasswordRecovery(email);
}
