import 'package:school_holandes/features/regent/domain/repositories/regent_repository.dart';

class ConvertAbsencesUseCase {
  const ConvertAbsencesUseCase(this._repository);

  final RegentRepository _repository;

  Future<void> call({
    required String licenseId,
    required List<String> recordIds,
  }) {
    return _repository.convertAbsences(
      licenseId: licenseId,
      recordIds: recordIds,
    );
  }
}
