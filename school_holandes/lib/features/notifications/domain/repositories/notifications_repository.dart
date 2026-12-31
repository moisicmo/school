import 'package:school_holandes/core/notifications/push_message.dart';

abstract class NotificationsRepository {
  Future<bool> wasPrompted();

  Future<bool> enable();

  Future<void> skip();

  Stream<void> keepRegistrationUpdated();

  Stream<PushMessage> watchMessages();
}
