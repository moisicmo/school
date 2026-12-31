import 'package:school_holandes/features/notifications/domain/repositories/notifications_repository.dart';

class SkipNotificationsUseCase {
  const SkipNotificationsUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<void> call() => _repository.skip();
}
