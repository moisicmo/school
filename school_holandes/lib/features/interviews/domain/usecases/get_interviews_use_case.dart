import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/interviews/domain/entities/interview.dart';
import 'package:school_holandes/features/interviews/domain/repositories/interviews_repository.dart';

class GetInterviewsUseCase {
  const GetInterviewsUseCase(this._repository);

  final InterviewsRepository _repository;

  Future<PagedResult<Interview>> call({required int page}) {
    return _repository.getInterviews(page: page);
  }
}
