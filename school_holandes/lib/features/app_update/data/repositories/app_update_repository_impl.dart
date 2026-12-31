import 'package:school_holandes/features/app_update/data/datasources/app_version_remote_data_source.dart';
import 'package:school_holandes/features/app_update/domain/entities/app_requirement.dart';
import 'package:school_holandes/features/app_update/domain/repositories/app_update_repository.dart';

class AppUpdateRepositoryImpl implements AppUpdateRepository {
  const AppUpdateRepositoryImpl(this._remoteDataSource);

  final AppVersionRemoteDataSource _remoteDataSource;

  @override
  Future<AppRequirement> getRequirement() {
    return _remoteDataSource.fetchRequirement();
  }
}
