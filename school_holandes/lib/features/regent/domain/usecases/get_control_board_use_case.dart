import 'package:school_holandes/features/regent/domain/entities/control_parallel.dart';
import 'package:school_holandes/features/regent/domain/repositories/regent_repository.dart';

class GetControlBoardUseCase {
  const GetControlBoardUseCase(this._repository);

  final RegentRepository _repository;

  Future<List<ControlParallel>> call(DateTime date) {
    return _repository.getControlBoard(date);
  }
}
