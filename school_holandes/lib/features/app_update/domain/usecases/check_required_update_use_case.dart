import 'package:school_holandes/features/app_update/domain/entities/app_requirement.dart';
import 'package:school_holandes/features/app_update/domain/repositories/app_update_repository.dart';

class CheckRequiredUpdateUseCase {
  const CheckRequiredUpdateUseCase(this._repository, this._installedVersion);

  final AppUpdateRepository _repository;
  final String _installedVersion;

  Future<AppRequirement?> call() async {
    try {
      final requirement = await _repository.getRequirement();
      return requirement.isOutdated(_installedVersion) ? requirement : null;
    } on Exception {
      return null;
    }
  }
}
