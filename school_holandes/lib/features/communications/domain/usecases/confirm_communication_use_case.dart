import 'package:school_holandes/features/communications/domain/repositories/communications_repository.dart';

class ConfirmCommunicationUseCase {
  const ConfirmCommunicationUseCase(this._repository);

  final CommunicationsRepository _repository;

  Future<void> call(String communicationId) {
    return _repository.confirmCommunication(communicationId);
  }
}
