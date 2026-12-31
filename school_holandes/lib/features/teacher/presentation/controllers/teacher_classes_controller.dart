import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_classes_use_case.dart';

class TeacherClassesController extends SafeChangeNotifier {
  TeacherClassesController({required this._getClasses});

  final GetClassesUseCase _getClasses;

  ViewStatus _status = ViewStatus.loading;
  List<ClassSlot> _slots = const [];

  ViewStatus get status => _status;
  List<ClassSlot> get slots => _slots;
  DateTime get today => DateTime.now();

  Future<void> refresh() => load(silent: _status == ViewStatus.success);

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      _status = ViewStatus.loading;
      notifyListeners();
    }

    try {
      _slots = await _getClasses(today);
      _status = ViewStatus.success;
    } catch (_) {
      if (!silent || _status != ViewStatus.success) {
        _status = ViewStatus.failure;
      }
    }
    notifyListeners();
  }
}
