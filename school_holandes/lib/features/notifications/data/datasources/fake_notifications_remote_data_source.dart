import 'package:school_holandes/features/notifications/data/datasources/notifications_remote_data_source.dart';

class FakeNotificationsRemoteDataSource
    implements NotificationsRemoteDataSource {
  const FakeNotificationsRemoteDataSource();

  static const latency = Duration(milliseconds: 300);

  @override
  Future<void> registerDevice({
    required String pushToken,
    required String platform,
    required String description,
  }) {
    return Future<void>.delayed(latency);
  }
}
