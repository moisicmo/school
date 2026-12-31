import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/core/network/paged_json.dart';
import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/communications/data/datasources/communications_remote_data_source.dart';
import 'package:school_holandes/features/communications/data/models/communication_model.dart';
import 'package:school_holandes/features/communications/domain/entities/communication.dart';

class ApiCommunicationsRemoteDataSource
    implements CommunicationsRemoteDataSource {
  const ApiCommunicationsRemoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<PagedResult<Communication>> getCommunications({
    required int page,
  }) async {
    final json = await _client.get(
      ApiConstants.communicationsEndpoint,
      queryParameters: PagedJson.query(page),
    );
    return PagedJson.parse<Communication>(json, CommunicationModel.fromJson);
  }

  @override
  Future<void> confirmCommunication(String communicationId) async {
    await _client.post(
      ApiConstants.confirmCommunicationEndpoint(communicationId),
    );
  }
}
