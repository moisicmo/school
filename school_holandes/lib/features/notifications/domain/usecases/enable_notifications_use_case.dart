import 'package:school_holandes/features/notifications/domain/repositories/notifications_repository.dart';

class EnableNotificationsUseCase {
  const EnableNotificationsUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<bool> call() => _repository.enable();
}
