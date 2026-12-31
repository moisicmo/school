import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/core/utils/fake_paging.dart';
import 'package:school_holandes/features/interviews/data/datasources/fake_interviews_data.dart';
import 'package:school_holandes/features/interviews/data/datasources/interviews_remote_data_source.dart';
import 'package:school_holandes/features/interviews/data/models/interview_model.dart';
import 'package:school_holandes/features/interviews/domain/entities/interview.dart';
import 'package:school_holandes/features/interviews/domain/entities/reschedule_request.dart';

class FakeInterviewsRemoteDataSource implements InterviewsRemoteDataSource {
  FakeInterviewsRemoteDataSource();

  final Map<String, String> _statusOverrides = {};

  @override
  Future<PagedResult<Interview>> getInterviews({required int page}) async {
    await Future<void>.delayed(FakeInterviewsData.latency);
    final all = FakeInterviewsData.interviews(DateTime.now(), _statusOverrides)
        .map(InterviewModel.fromJson)
        .cast<Interview>()
        .toList();
    return FakePaging.slice(all, page);
  }

  @override
  Future<void> confirmInterview(String interviewId) async {
    await Future<void>.delayed(FakeInterviewsData.latency);
    _statusOverrides[interviewId] = FakeInterviewsData.confirmedStatus;
  }

  @override
  Future<void> requestReschedule(
    String interviewId,
    RescheduleRequest request,
  ) async {
    await Future<void>.delayed(FakeInterviewsData.latency);
    _statusOverrides[interviewId] = FakeInterviewsData.rescheduleStatus;
  }
}
