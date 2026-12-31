import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:school_holandes/core/notifications/push_message.dart';
import 'package:school_holandes/core/notifications/push_messaging_service.dart';

class FirebasePushMessagingService implements PushMessagingService {
  FirebasePushMessagingService._(this._messaging);

  static Future<FirebasePushMessagingService> initialize() async {
    await Firebase.initializeApp();
    return FirebasePushMessagingService._(FirebaseMessaging.instance);
  }

  final FirebaseMessaging _messaging;

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    final status = settings.authorizationStatus;
    return status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> readToken() => _messaging.getToken();

  @override
  Stream<String> get tokenChanges => _messaging.onTokenRefresh;

  @override
  Stream<PushMessage> get foregroundMessages {
    return FirebaseMessaging.onMessage
        .where((message) => message.notification != null)
        .map(
          (message) => PushMessage(
            title: message.notification?.title ?? '',
            body: message.notification?.body ?? '',
          ),
        );
  }
}
