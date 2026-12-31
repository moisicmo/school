import 'package:dio/dio.dart';
import 'package:school_holandes/core/config/app_config.dart';
import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/features/app_update/data/datasources/app_version_remote_data_source.dart';
import 'package:school_holandes/features/app_update/data/models/app_requirement_model.dart';
import 'package:school_holandes/features/app_update/domain/entities/app_requirement.dart';

class WebAppVersionRemoteDataSource implements AppVersionRemoteDataSource {
  const WebAppVersionRemoteDataSource();

  @override
  Future<AppRequirement> fetchRequirement() async {
    final client = Dio(
      BaseOptions(
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
      ),
    );
    final response = await client.get<Object?>(
      '${AppConfig.webBaseUrl}${AppConfig.versionPath}',
    );
    return AppRequirementModel.fromJson(response.data);
  }
}
