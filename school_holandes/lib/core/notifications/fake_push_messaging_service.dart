import 'package:school_holandes/core/notifications/push_message.dart';
import 'package:school_holandes/core/notifications/push_messaging_service.dart';

class FakePushMessagingService implements PushMessagingService {
  const FakePushMessagingService();

  static const token = 'fake-push-token';

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<String?> readToken() async => token;

  @override
  Stream<String> get tokenChanges => const Stream<String>.empty();

  @override
  Stream<PushMessage> get foregroundMessages {
    return const Stream<PushMessage>.empty();
  }
}
