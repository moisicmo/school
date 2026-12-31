import 'package:school_holandes/app/app_dependencies.dart';
import 'package:school_holandes/core/constants/storage_keys.dart';
import 'package:school_holandes/core/storage/flags_storage.dart';
import 'package:school_holandes/core/storage/token_storage.dart';
import 'package:school_holandes/features/app_update/data/datasources/app_version_remote_data_source.dart';
import 'package:school_holandes/features/app_update/domain/entities/app_requirement.dart';

class InMemoryTokenStorage implements TokenStorage {
  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> save({required String accessToken, String? refreshToken}) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
  }
}

class InMemoryFlagsStorage implements FlagsStorage {
  final Map<String, bool> _values = {StorageKeys.notificationsPrompted: true};

  @override
  Future<bool> read(String key) async => _values[key] ?? false;

  @override
  Future<void> write(String key, {required bool value}) async {
    _values[key] = value;
  }
}

class FixedVersionDataSource implements AppVersionRemoteDataSource {
  const FixedVersionDataSource(this.minimumVersion);

  final String minimumVersion;

  @override
  Future<AppRequirement> fetchRequirement() async {
    return AppRequirement(minimumVersion: minimumVersion, storeUrl: '');
  }
}

AppDependencies testDependencies(
  TokenStorage storage, {
  String minimumVersion = '0.0.0',
}) {
  return AppDependencies.create(
    tokenStorage: storage,
    flagsStorage: InMemoryFlagsStorage(),
    versionDataSource: FixedVersionDataSource(minimumVersion),
  );
}
