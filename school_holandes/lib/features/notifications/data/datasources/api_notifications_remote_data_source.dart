import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/features/notifications/data/datasources/notifications_remote_data_source.dart';

class ApiNotificationsRemoteDataSource
    implements NotificationsRemoteDataSource {
  const ApiNotificationsRemoteDataSource(this._client);

  static const _pushTokenKey = 'tokenPush';
  static const _platformKey = 'plataforma';
  static const _descriptionKey = 'descripcion';

  final ApiClient _client;

  @override
  Future<void> registerDevice({
    required String pushToken,
    required String platform,
    required String description,
  }) async {
    await _client.post(
      ApiConstants.devicesEndpoint,
      body: {
        _pushTokenKey: '${ApiConstants.pushTokenPrefix}$pushToken',
        _platformKey: platform,
        _descriptionKey: description,
      },
    );
  }
}
