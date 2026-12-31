import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/regent/domain/entities/control_parallel.dart';
import 'package:school_holandes/features/regent/domain/entities/license.dart';
import 'package:school_holandes/features/regent/domain/entities/license_draft.dart';
import 'package:school_holandes/features/regent/domain/entities/license_result.dart';
import 'package:school_holandes/features/regent/domain/entities/student_option.dart';

abstract class RegentRemoteDataSource {
  Future<List<ControlParallel>> getControlBoard(DateTime date);

  Future<PagedResult<License>> getActiveLicenses(
    DateTime date, {
    required int page,
  });

  Future<List<StudentOption>> searchStudents(String query);

  Future<LicenseResult> registerLicense(LicenseDraft draft);

  Future<void> convertAbsences({
    required String licenseId,
    required List<String> recordIds,
  });
}
