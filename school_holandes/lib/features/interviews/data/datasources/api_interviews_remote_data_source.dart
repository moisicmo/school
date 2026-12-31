import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/core/network/paged_json.dart';
import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/interviews/data/datasources/interviews_remote_data_source.dart';
import 'package:school_holandes/features/interviews/data/models/interview_model.dart';
import 'package:school_holandes/features/interviews/data/models/reschedule_request_model.dart';
import 'package:school_holandes/features/interviews/domain/entities/interview.dart';
import 'package:school_holandes/features/interviews/domain/entities/reschedule_request.dart';

class ApiInterviewsRemoteDataSource implements InterviewsRemoteDataSource {
  const ApiInterviewsRemoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<PagedResult<Interview>> getInterviews({required int page}) async {
    final json = await _client.get(
      ApiConstants.interviewsEndpoint,
      queryParameters: PagedJson.query(page),
    );
    return PagedJson.parse<Interview>(json, InterviewModel.fromJson);
  }

  @override
  Future<void> confirmInterview(String interviewId) async {
    await _client.post(ApiConstants.confirmInterviewEndpoint(interviewId));
  }

  @override
  Future<void> requestReschedule(
    String interviewId,
    RescheduleRequest request,
  ) async {
    await _client.post(
      ApiConstants.rescheduleInterviewEndpoint(interviewId),
      body: RescheduleRequestModel(request).toJson(),
    );
  }
}
