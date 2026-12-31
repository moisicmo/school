import 'package:school_holandes/features/parent/domain/entities/student_day.dart';
import 'package:school_holandes/features/parent/domain/repositories/parent_repository.dart';

class GetStudentDayUseCase {
  const GetStudentDayUseCase(this._repository);

  final ParentRepository _repository;

  Future<StudentDay?> call(int studentCode) {
    return _repository.getStudentDay(studentCode);
  }
}
