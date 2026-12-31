import 'package:school_holandes/features/notifications/domain/repositories/notifications_repository.dart';

class KeepPushRegistrationUpdatedUseCase {
  const KeepPushRegistrationUpdatedUseCase(this._repository);

  final NotificationsRepository _repository;

  Stream<void> call() => _repository.keepRegistrationUpdated();
}
