import 'package:school_holandes/features/notifications/domain/repositories/notifications_repository.dart';

class ShouldPromptNotificationsUseCase {
  const ShouldPromptNotificationsUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<bool> call() async => !await _repository.wasPrompted();
}
