import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/interviews/domain/entities/interview.dart';
import 'package:school_holandes/features/interviews/domain/entities/reschedule_request.dart';

abstract class InterviewsRemoteDataSource {
  Future<PagedResult<Interview>> getInterviews({required int page});

  Future<void> confirmInterview(String interviewId);

  Future<void> requestReschedule(String interviewId, RescheduleRequest request);
}
