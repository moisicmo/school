import 'package:school_holandes/features/parent/data/datasources/fake_parent_data.dart';
import 'package:school_holandes/features/parent/data/datasources/parent_overview_remote_data_source.dart';
import 'package:school_holandes/features/parent/data/models/parent_overview_model.dart';
import 'package:school_holandes/features/parent/domain/entities/parent_overview.dart';

class FakeParentOverviewRemoteDataSource
    implements ParentOverviewRemoteDataSource {
  const FakeParentOverviewRemoteDataSource();

  @override
  Future<ParentOverview> getOverview() async {
    await Future<void>.delayed(FakeParentData.latency);
    return ParentOverviewModel.fromJson(
      profile: FakeParentData.profile,
      children: FakeParentData.children,
      unreadCommunications: FakeParentData.unreadCommunications,
    );
  }
}
