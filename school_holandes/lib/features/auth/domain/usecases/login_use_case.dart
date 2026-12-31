import 'package:school_holandes/features/auth/domain/entities/auth_session.dart';
import 'package:school_holandes/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call({
    required String username,
    required String password,
    String? closeSessionId,
  }) {
    return _repository.login(
      username: username,
      password: password,
      closeSessionId: closeSessionId,
    );
  }
}
