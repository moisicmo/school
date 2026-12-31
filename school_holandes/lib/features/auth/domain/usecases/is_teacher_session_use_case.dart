import 'package:school_holandes/features/auth/domain/repositories/auth_repository.dart';

class IsTeacherSessionUseCase {
  const IsTeacherSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<bool> call() => _repository.isTeacherSession();
}
