import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/features/teacher/domain/entities/correction_request.dart';
import 'package:school_holandes/features/teacher/domain/entities/taken_list.dart';
import 'package:school_holandes/features/teacher/domain/usecases/correct_record_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_taken_list_use_case.dart';

class TakenListController extends SafeChangeNotifier {
  TakenListController({
    required this._getTakenList,
    required this._correctRecord,
    required this._listId,
  });

  final GetTakenListUseCase _getTakenList;
  final CorrectRecordUseCase _correctRecord;
  final String _listId;

  ViewStatus _status = ViewStatus.loading;
  TakenList? _list;
  String? _errorMessage;

  ViewStatus get status => _status;
  TakenList? get list => _list;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      _list = await _getTakenList(_listId);
      _status = ViewStatus.success;
    } catch (_) {
      _status = ViewStatus.failure;
    }
    notifyListeners();
  }

  Future<bool> correct(CorrectionRequest request) async {
    _errorMessage = null;

    try {
      await _correctRecord(request);
    } on ApiException catch (error) {
      _errorMessage = _messageFor(error);
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = AppStrings.correctionFailed;
      notifyListeners();
      return false;
    }

    await _reloadQuietly();
    notifyListeners();
    return true;
  }

  Future<void> _reloadQuietly() async {
    try {
      _list = await _getTakenList(_listId);
    } catch (_) {}
  }

  String _messageFor(ApiException error) {
    switch (error.code) {
      case ApiErrorCodes.sameMark:
        return AppStrings.sameMarkError;
      case ApiErrorCodes.correctionWindowExpired:
        return AppStrings.correctionExpired;
    }
    return AppStrings.correctionFailed;
  }
}
