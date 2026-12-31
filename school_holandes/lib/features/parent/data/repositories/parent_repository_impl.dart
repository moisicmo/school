import 'package:school_holandes/features/parent/data/datasources/parent_overview_remote_data_source.dart';
import 'package:school_holandes/features/parent/data/datasources/student_day_remote_data_source.dart';
import 'package:school_holandes/features/parent/domain/entities/parent_overview.dart';
import 'package:school_holandes/features/parent/domain/entities/student_day.dart';
import 'package:school_holandes/features/parent/domain/repositories/parent_repository.dart';

class ParentRepositoryImpl implements ParentRepository {
  const ParentRepositoryImpl({
    required this._overviewDataSource,
    required this._studentDayDataSource,
  });

  final ParentOverviewRemoteDataSource _overviewDataSource;
  final StudentDayRemoteDataSource _studentDayDataSource;

  @override
  Future<ParentOverview> getOverview() => _overviewDataSource.getOverview();

  @override
  Future<StudentDay?> getStudentDay(int studentCode) {
    return _studentDayDataSource.getStudentDay(studentCode);
  }
}
