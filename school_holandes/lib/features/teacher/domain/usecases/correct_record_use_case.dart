import 'package:school_holandes/features/teacher/domain/repositories/teacher_repository.dart';
import 'package:school_holandes/features/teacher/domain/entities/correction_request.dart';

class CorrectRecordUseCase {
  const CorrectRecordUseCase(this._repository);

  final TeacherRepository _repository;

  Future<void> call(CorrectionRequest request) {
    return _repository.correctRecord(request);
  }
}
