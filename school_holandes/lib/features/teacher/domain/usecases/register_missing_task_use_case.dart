import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/domain/repositories/teacher_repository.dart';

class RegisterMissingTaskUseCase {
  const RegisterMissingTaskUseCase(this._repository);

  final TeacherRepository _repository;

  Future<void> call({
    required ClassSlot slot,
    required String description,
    required List<int> studentCodes,
  }) {
    return _repository.registerMissingTask(
      slot: slot,
      description: description,
      studentCodes: studentCodes,
    );
  }
}
