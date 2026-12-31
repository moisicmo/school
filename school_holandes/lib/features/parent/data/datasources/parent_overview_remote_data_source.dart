import 'package:school_holandes/features/parent/domain/entities/parent_overview.dart';

abstract class ParentOverviewRemoteDataSource {
  Future<ParentOverview> getOverview();
}
