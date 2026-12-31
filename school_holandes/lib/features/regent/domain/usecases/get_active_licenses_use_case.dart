import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/regent/domain/entities/license.dart';
import 'package:school_holandes/features/regent/domain/repositories/regent_repository.dart';

class GetActiveLicensesUseCase {
  const GetActiveLicensesUseCase(this._repository);

  final RegentRepository _repository;

  Future<PagedResult<License>> call(DateTime date, {required int page}) {
    return _repository.getActiveLicenses(date, page: page);
  }
}
