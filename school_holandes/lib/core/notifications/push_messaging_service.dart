import 'package:school_holandes/core/notifications/push_message.dart';

abstract class PushMessagingService {
  Future<bool> requestPermission();

  Future<String?> readToken();

  Stream<String> get tokenChanges;

  Stream<PushMessage> get foregroundMessages;
}
