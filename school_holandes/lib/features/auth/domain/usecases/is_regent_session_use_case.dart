import 'package:school_holandes/features/auth/domain/repositories/auth_repository.dart';

class IsRegentSessionUseCase {
  const IsRegentSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<bool> call() => _repository.isRegentSession();
}
