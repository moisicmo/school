import 'package:school_holandes/features/app_update/domain/entities/app_requirement.dart';

abstract class AppVersionRemoteDataSource {
  Future<AppRequirement> fetchRequirement();
}
