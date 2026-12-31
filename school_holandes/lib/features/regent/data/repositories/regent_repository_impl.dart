import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/regent/data/datasources/regent_remote_data_source.dart';
import 'package:school_holandes/features/regent/domain/entities/control_parallel.dart';
import 'package:school_holandes/features/regent/domain/entities/license.dart';
import 'package:school_holandes/features/regent/domain/entities/license_draft.dart';
import 'package:school_holandes/features/regent/domain/entities/license_result.dart';
import 'package:school_holandes/features/regent/domain/entities/student_option.dart';
import 'package:school_holandes/features/regent/domain/repositories/regent_repository.dart';

class RegentRepositoryImpl implements RegentRepository {
  const RegentRepositoryImpl(this._dataSource);

  final RegentRemoteDataSource _dataSource;

  @override
  Future<List<ControlParallel>> getControlBoard(DateTime date) {
    return _dataSource.getControlBoard(date);
  }

  @override
  Future<PagedResult<License>> getActiveLicenses(
    DateTime date, {
    required int page,
  }) {
    return _dataSource.getActiveLicenses(date, page: page);
  }

  @override
  Future<List<StudentOption>> searchStudents(String query) {
    return _dataSource.searchStudents(query);
  }

  @override
  Future<LicenseResult> registerLicense(LicenseDraft draft) {
    return _dataSource.registerLicense(draft);
  }

  @override
  Future<void> convertAbsences({
    required String licenseId,
    required List<String> recordIds,
  }) {
    return _dataSource.convertAbsences(
      licenseId: licenseId,
      recordIds: recordIds,
    );
  }
}
