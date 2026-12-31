import 'package:school_holandes/features/teacher/domain/repositories/teacher_repository.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';

class GetClassesUseCase {
  const GetClassesUseCase(this._repository);

  final TeacherRepository _repository;

  Future<List<ClassSlot>> call(DateTime date) {
    return _repository.getClasses(date);
  }
}
