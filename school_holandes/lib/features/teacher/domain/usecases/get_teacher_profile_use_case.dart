import 'package:school_holandes/features/teacher/domain/repositories/teacher_repository.dart';
import 'package:school_holandes/features/teacher/domain/entities/teacher_profile.dart';

class GetTeacherProfileUseCase {
  const GetTeacherProfileUseCase(this._repository);

  final TeacherRepository _repository;

  Future<TeacherProfile> call() {
    return _repository.getProfile();
  }
}
