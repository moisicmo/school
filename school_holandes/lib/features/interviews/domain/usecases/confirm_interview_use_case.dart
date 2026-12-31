import 'package:school_holandes/features/interviews/domain/repositories/interviews_repository.dart';

class ConfirmInterviewUseCase {
  const ConfirmInterviewUseCase(this._repository);

  final InterviewsRepository _repository;

  Future<void> call(String interviewId) {
    return _repository.confirmInterview(interviewId);
  }
}
