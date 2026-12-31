import 'package:school_holandes/features/teacher/domain/repositories/teacher_repository.dart';
import 'package:school_holandes/features/teacher/domain/entities/taken_list.dart';

class GetTakenListUseCase {
  const GetTakenListUseCase(this._repository);

  final TeacherRepository _repository;

  Future<TakenList> call(String listId) {
    return _repository.getTakenList(listId);
  }
}
