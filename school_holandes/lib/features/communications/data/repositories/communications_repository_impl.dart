import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/communications/data/datasources/communications_remote_data_source.dart';
import 'package:school_holandes/features/communications/domain/entities/communication.dart';
import 'package:school_holandes/features/communications/domain/repositories/communications_repository.dart';

class CommunicationsRepositoryImpl implements CommunicationsRepository {
  const CommunicationsRepositoryImpl(this._dataSource);

  final CommunicationsRemoteDataSource _dataSource;

  @override
  Future<PagedResult<Communication>> getCommunications({required int page}) {
    return _dataSource.getCommunications(page: page);
  }

  @override
  Future<void> confirmCommunication(String communicationId) {
    return _dataSource.confirmCommunication(communicationId);
  }
}
