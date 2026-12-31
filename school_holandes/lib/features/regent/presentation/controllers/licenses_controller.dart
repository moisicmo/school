import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/state/paged_list.dart';
import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/features/regent/domain/entities/license.dart';
import 'package:school_holandes/features/regent/domain/entities/license_draft.dart';
import 'package:school_holandes/features/regent/domain/entities/license_result.dart';
import 'package:school_holandes/features/regent/domain/entities/student_option.dart';
import 'package:school_holandes/features/regent/domain/usecases/convert_absences_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/get_active_licenses_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/register_license_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/search_students_use_case.dart';
import 'package:school_holandes/features/teacher/domain/entities/license_medium.dart';

class LicensesController extends SafeChangeNotifier {
  LicensesController({
    required this._getActiveLicenses,
    required this._searchStudents,
    required this._registerLicense,
    required this._convertAbsences,
  });

  final GetActiveLicensesUseCase _getActiveLicenses;
  final SearchStudentsUseCase _searchStudents;
  final RegisterLicenseUseCase _registerLicense;
  final ConvertAbsencesUseCase _convertAbsences;

  ViewStatus _status = ViewStatus.loading;
  late final PagedList<License> _list = PagedList<License>(
    (page) => _getActiveLicenses(_today, page: page),
  );
  bool _isLoadingMore = false;
  StudentOption? _student;
  late DateTime _from = _today;
  late DateTime _to = _today;
  LicenseMedium _medium = LicenseMedium.inPerson;
  bool _isSaving = false;
  String? _errorMessage;
  LicenseResult? _lastResult;

  ViewStatus get status => _status;
  List<License> get licenses => _list.items;
  bool get hasMore => _list.hasMore;
  bool get isLoadingMore => _isLoadingMore;
  StudentOption? get student => _student;
  DateTime get from => _from;
  DateTime get to => _to;
  LicenseMedium get medium => _medium;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  LicenseResult? get lastResult => _lastResult;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      await _list.loadFirst();
      _status = ViewStatus.success;
    } catch (_) {
      _status = ViewStatus.failure;
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_status == ViewStatus.failure) return load();
    if (_status == ViewStatus.loading) return;

    await _list.tryRefreshLoaded();
    notifyListeners();
  }

  Future<bool> loadMore() async {
    if (_isLoadingMore || !_list.hasMore) return true;

    _isLoadingMore = true;
    notifyListeners();

    var loaded = true;
    try {
      await _list.loadNext();
    } catch (_) {
      loaded = false;
    }
    _isLoadingMore = false;
    notifyListeners();
    return loaded;
  }

  Future<List<StudentOption>> search(String query) => _searchStudents(query);

  void selectStudent(StudentOption student) {
    _student = student;
    notifyListeners();
  }

  void setFrom(DateTime date) {
    _from = date;
    if (_to.isBefore(date)) _to = date;
    notifyListeners();
  }

  void setTo(DateTime date) {
    _to = date;
    notifyListeners();
  }

  void setMedium(LicenseMedium medium) {
    _medium = medium;
    notifyListeners();
  }

  Future<bool> register(String reason) async {
    final student = _student;
    if (student == null) {
      _errorMessage = AppStrings.pickStudentFirst;
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    _lastResult = null;
    notifyListeners();

    var saved = true;
    try {
      _lastResult = await _registerLicense(
        LicenseDraft(
          studentCode: student.code,
          from: _from,
          to: _to,
          reason: reason,
          medium: _medium,
        ),
      );
      _student = null;
      _from = _today;
      _to = _today;
    } on ApiException catch (error) {
      saved = false;
      _errorMessage = _messageFor(error);
    } catch (_) {
      saved = false;
      _errorMessage = AppStrings.licenseFailed;
    }
    if (saved) await _list.tryRefreshLoaded();
    _isSaving = false;
    notifyListeners();
    return saved;
  }

  Future<bool> convertAbsences() async {
    final result = _lastResult;
    if (result == null || result.convertibleRecordIds.isEmpty) return false;

    try {
      await _convertAbsences(
        licenseId: result.id,
        recordIds: result.convertibleRecordIds,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  String _messageFor(ApiException error) {
    switch (error.code) {
      case ApiErrorCodes.hourLimitExceeded:
        return AppStrings.hourLimitExceeded;
      case ApiErrorCodes.invalidDates:
        return AppStrings.invalidDates;
      case ApiErrorCodes.overlappingLicense:
        return AppStrings.overlappingLicense;
    }
    return AppStrings.licenseFailed;
  }
}
