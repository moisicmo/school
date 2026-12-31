import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/features/parent/data/datasources/parent_overview_remote_data_source.dart';
import 'package:school_holandes/features/parent/data/models/parent_overview_model.dart';
import 'package:school_holandes/features/parent/domain/entities/parent_overview.dart';

class ApiParentOverviewRemoteDataSource
    implements ParentOverviewRemoteDataSource {
  const ApiParentOverviewRemoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<ParentOverview> getOverview() async {
    final profile = await _client.get(ApiConstants.profileEndpoint);
    final children = await _client.getList(ApiConstants.childrenEndpoint);
    return ParentOverviewModel.fromJson(profile: profile, children: children);
  }
}
