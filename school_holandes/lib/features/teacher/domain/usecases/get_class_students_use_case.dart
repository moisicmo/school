import 'package:school_holandes/features/teacher/domain/repositories/teacher_repository.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_student.dart';

class GetClassStudentsUseCase {
  const GetClassStudentsUseCase(this._repository);

  final TeacherRepository _repository;

  Future<List<ClassStudent>> call(ClassSlot slot) {
    return _repository.getClassStudents(slot);
  }
}
