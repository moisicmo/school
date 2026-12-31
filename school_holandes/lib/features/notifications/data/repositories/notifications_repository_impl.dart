import 'package:school_holandes/core/constants/storage_keys.dart';
import 'package:school_holandes/core/device/device_info.dart';
import 'package:school_holandes/core/notifications/push_message.dart';
import 'package:school_holandes/core/notifications/push_messaging_service.dart';
import 'package:school_holandes/core/storage/flags_storage.dart';
import 'package:school_holandes/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:school_holandes/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl({
    required this._remoteDataSource,
    required this._pushService,
    required this._flagsStorage,
    required this._deviceInfoProvider,
  });

  final NotificationsRemoteDataSource _remoteDataSource;
  final PushMessagingService _pushService;
  final FlagsStorage _flagsStorage;
  final DeviceInfoProvider _deviceInfoProvider;

  @override
  Future<bool> wasPrompted() {
    return _flagsStorage.read(StorageKeys.notificationsPrompted);
  }

  @override
  Future<bool> enable() async {
    await _markPrompted();

    final granted = await _pushService.requestPermission();
    if (!granted) return false;

    final token = await _pushService.readToken();
    if (token == null) return false;

    await _register(token);
    await _flagsStorage.write(StorageKeys.notificationsEnabled, value: true);
    return true;
  }

  @override
  Future<void> skip() => _markPrompted();

  @override
  Stream<void> keepRegistrationUpdated() async* {
    if (await _flagsStorage.read(StorageKeys.notificationsEnabled)) {
      final token = await _pushService.readToken();
      if (token != null && await _tryRegister(token)) yield null;
    }

    await for (final token in _pushService.tokenChanges) {
      final enabled = await _flagsStorage.read(StorageKeys.notificationsEnabled);
      if (enabled && await _tryRegister(token)) yield null;
    }
  }

  @override
  Stream<PushMessage> watchMessages() => _pushService.foregroundMessages;

  Future<bool> _tryRegister(String token) async {
    try {
      await _register(token);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _register(String token) {
    final device = _deviceInfoProvider.read();
    return _remoteDataSource.registerDevice(
      pushToken: token,
      platform: device.pushPlatform,
      description: device.description,
    );
  }

  Future<void> _markPrompted() {
    return _flagsStorage.write(StorageKeys.notificationsPrompted, value: true);
  }
}
