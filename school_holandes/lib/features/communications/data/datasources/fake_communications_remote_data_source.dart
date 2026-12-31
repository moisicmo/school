import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/core/utils/fake_paging.dart';
import 'package:school_holandes/features/communications/data/datasources/communications_remote_data_source.dart';
import 'package:school_holandes/features/communications/data/datasources/fake_communications_data.dart';
import 'package:school_holandes/features/communications/data/models/communication_model.dart';
import 'package:school_holandes/features/communications/domain/entities/communication.dart';

class FakeCommunicationsRemoteDataSource
    implements CommunicationsRemoteDataSource {
  FakeCommunicationsRemoteDataSource();

  final Set<String> _confirmedIds = {};

  @override
  Future<PagedResult<Communication>> getCommunications({
    required int page,
  }) async {
    await Future<void>.delayed(FakeCommunicationsData.latency);
    final all = FakeCommunicationsData.communications(
      DateTime.now(),
      _confirmedIds,
    ).map(CommunicationModel.fromJson).cast<Communication>().toList();
    return FakePaging.slice(all, page);
  }

  @override
  Future<void> confirmCommunication(String communicationId) async {
    await Future<void>.delayed(FakeCommunicationsData.latency);
    _confirmedIds.add(communicationId);
  }
}
