import 'package:school_holandes/core/notifications/push_message.dart';
import 'package:school_holandes/features/notifications/domain/repositories/notifications_repository.dart';

class WatchPushMessagesUseCase {
  const WatchPushMessagesUseCase(this._repository);

  final NotificationsRepository _repository;

  Stream<PushMessage> call() => _repository.watchMessages();
}
