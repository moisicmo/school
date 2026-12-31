abstract class NotificationsRemoteDataSource {
  Future<void> registerDevice({
    required String pushToken,
    required String platform,
    required String description,
  });
}
