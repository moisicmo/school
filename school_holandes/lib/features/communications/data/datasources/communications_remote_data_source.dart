import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/communications/domain/entities/communication.dart';

abstract class CommunicationsRemoteDataSource {
  Future<PagedResult<Communication>> getCommunications({required int page});

  Future<void> confirmCommunication(String communicationId);
}
