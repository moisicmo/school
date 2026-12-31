import 'package:school_holandes/features/regent/domain/entities/student_option.dart';
import 'package:school_holandes/features/regent/domain/repositories/regent_repository.dart';

class SearchStudentsUseCase {
  const SearchStudentsUseCase(this._repository);

  final RegentRepository _repository;

  Future<List<StudentOption>> call(String query) {
    return _repository.searchStudents(query);
  }
}
