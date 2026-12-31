import 'package:school_holandes/features/regent/domain/entities/license_result.dart';
import 'package:school_holandes/features/regent/domain/entities/license_draft.dart';
import 'package:school_holandes/features/regent/domain/repositories/regent_repository.dart';

class RegisterLicenseUseCase {
  const RegisterLicenseUseCase(this._repository);

  final RegentRepository _repository;

  Future<LicenseResult> call(LicenseDraft draft) {
    return _repository.registerLicense(draft);
  }
}
