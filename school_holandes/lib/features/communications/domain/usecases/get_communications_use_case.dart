import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/communications/domain/entities/communication.dart';
import 'package:school_holandes/features/communications/domain/repositories/communications_repository.dart';

class GetCommunicationsUseCase {
  const GetCommunicationsUseCase(this._repository);

  final CommunicationsRepository _repository;

  Future<PagedResult<Communication>> call({required int page}) {
    return _repository.getCommunications(page: page);
  }
}
