import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/interviews/data/datasources/interviews_remote_data_source.dart';
import 'package:school_holandes/features/interviews/domain/entities/interview.dart';
import 'package:school_holandes/features/interviews/domain/entities/reschedule_request.dart';
import 'package:school_holandes/features/interviews/domain/repositories/interviews_repository.dart';

class InterviewsRepositoryImpl implements InterviewsRepository {
  const InterviewsRepositoryImpl(this._dataSource);

  final InterviewsRemoteDataSource _dataSource;

  @override
  Future<PagedResult<Interview>> getInterviews({required int page}) {
    return _dataSource.getInterviews(page: page);
  }

  @override
  Future<void> confirmInterview(String interviewId) {
    return _dataSource.confirmInterview(interviewId);
  }

  @override
  Future<void> requestReschedule(
    String interviewId,
    RescheduleRequest request,
  ) {
    return _dataSource.requestReschedule(interviewId, request);
  }
}
