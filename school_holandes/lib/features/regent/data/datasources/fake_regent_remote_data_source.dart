import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/core/utils/fake_paging.dart';
import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/features/regent/data/datasources/fake_regent_data.dart';
import 'package:school_holandes/features/regent/data/datasources/regent_remote_data_source.dart';
import 'package:school_holandes/features/regent/data/models/control_parallel_model.dart';
import 'package:school_holandes/features/regent/data/models/license_model.dart';
import 'package:school_holandes/features/regent/data/models/student_option_model.dart';
import 'package:school_holandes/features/regent/domain/entities/control_parallel.dart';
import 'package:school_holandes/features/regent/domain/entities/license.dart';
import 'package:school_holandes/features/regent/domain/entities/license_draft.dart';
import 'package:school_holandes/features/regent/domain/entities/license_result.dart';
import 'package:school_holandes/features/regent/domain/entities/student_option.dart';

class FakeRegentRemoteDataSource implements RegentRemoteDataSource {
  FakeRegentRemoteDataSource() {
    final today = DateTime.now();
    _licenses.add(
      FakeRegentData.license(
        id: 'fake-license-0',
        student: FakeRegentData.students[1],
        from: today.subtract(const Duration(days: 1)),
        to: today,
        reason: 'Viaje familiar',
      ),
    );
  }

  final List<Map<String, dynamic>> _licenses = [];

  @override
  Future<List<ControlParallel>> getControlBoard(DateTime date) async {
    await _wait();
    final json = FakeRegentData.controlBoard();
    return (json['paralelos'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(ControlParallelModel.fromJson)
        .toList();
  }

  @override
  Future<PagedResult<License>> getActiveLicenses(
    DateTime date, {
    required int page,
  }) async {
    await _wait();
    final all = _licenses.reversed
        .map(LicenseModel.fromJson)
        .cast<License>()
        .toList();
    return FakePaging.slice(all, page);
  }

  @override
  Future<List<StudentOption>> searchStudents(String query) async {
    await _wait();
    final needle = query.trim().toLowerCase();
    return FakeRegentData.students
        .map(FakeRegentData.studentJson)
        .map(StudentOptionModel.fromJson)
        .where((student) => student.fullName.toLowerCase().contains(needle))
        .toList();
  }

  @override
  Future<LicenseResult> registerLicense(LicenseDraft draft) async {
    await _wait();
    if (draft.to.isBefore(draft.from)) {
      throw const ApiException(
        type: ApiErrorType.server,
        code: ApiErrorCodes.invalidDates,
      );
    }
    final student = FakeRegentData.students.firstWhere(
      (item) => item['codigo'] == draft.studentCode,
    );
    final id = 'fake-license-${_licenses.length + 1}';
    _licenses.add(
      FakeRegentData.license(
        id: id,
        student: student,
        from: draft.from,
        to: draft.to,
        reason: draft.reason,
      ),
    );
    final hasAbsence = draft.studentCode == FakeRegentData.studentWithAbsence;
    return LicenseResult(
      id: id,
      convertibleRecordIds: hasAbsence
          ? const [FakeRegentData.absenceRecordId]
          : const [],
    );
  }

  @override
  Future<void> convertAbsences({
    required String licenseId,
    required List<String> recordIds,
  }) => _wait();

  Future<void> _wait() => Future<void>.delayed(FakeRegentData.latency);
}
