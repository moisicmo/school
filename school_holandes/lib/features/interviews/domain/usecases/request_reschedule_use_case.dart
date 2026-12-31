import 'package:school_holandes/features/interviews/domain/entities/reschedule_request.dart';
import 'package:school_holandes/features/interviews/domain/repositories/interviews_repository.dart';

class RequestRescheduleUseCase {
  const RequestRescheduleUseCase(this._repository);

  final InterviewsRepository _repository;

  Future<void> call(String interviewId, RescheduleRequest request) {
    return _repository.requestReschedule(interviewId, request);
  }
}
