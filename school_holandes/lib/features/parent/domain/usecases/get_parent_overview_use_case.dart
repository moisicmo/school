import 'package:school_holandes/features/parent/domain/entities/parent_overview.dart';
import 'package:school_holandes/features/parent/domain/repositories/parent_repository.dart';

class GetParentOverviewUseCase {
  const GetParentOverviewUseCase(this._repository);

  final ParentRepository _repository;

  Future<ParentOverview> call() => _repository.getOverview();
}
