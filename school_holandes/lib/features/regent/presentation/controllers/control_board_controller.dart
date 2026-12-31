import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/features/regent/domain/entities/control_parallel.dart';
import 'package:school_holandes/features/regent/domain/usecases/get_control_board_use_case.dart';

class ControlBoardController extends SafeChangeNotifier {
  ControlBoardController({required this._getControlBoard});

  final GetControlBoardUseCase _getControlBoard;

  ViewStatus _status = ViewStatus.loading;
  List<ControlParallel> _parallels = const [];

  ViewStatus get status => _status;
  DateTime get today => DateTime.now();

  List<ControlParallel> get pending {
    return _parallels.where((item) => !item.isTaken).toList();
  }

  List<ControlParallel> get taken {
    return _parallels.where((item) => item.isTaken).toList();
  }

  bool get isEmpty => _parallels.isEmpty;

  Future<void> refresh() async {
    if (_status != ViewStatus.success) return load();

    try {
      _parallels = await _getControlBoard(today);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      _parallels = await _getControlBoard(today);
      _status = ViewStatus.success;
    } catch (_) {
      _status = ViewStatus.failure;
    }
    notifyListeners();
  }
}
