import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_student.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_class_students_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_classes_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/register_missing_task_use_case.dart';

class MissingTasksController extends SafeChangeNotifier {
  MissingTasksController({
    required this._getClasses,
    required this._getClassStudents,
    required this._registerMissingTask,
  });

  final GetClassesUseCase _getClasses;
  final GetClassStudentsUseCase _getClassStudents;
  final RegisterMissingTaskUseCase _registerMissingTask;

  ViewStatus _status = ViewStatus.loading;
  ViewStatus _studentsStatus = ViewStatus.success;
  List<ClassSlot> _slots = const [];
  List<ClassStudent> _students = const [];
  ClassSlot? _selectedSlot;
  final Set<int> _selectedCodes = {};
  bool _isSaving = false;

  ViewStatus get status => _status;
  ViewStatus get studentsStatus => _studentsStatus;
  List<ClassSlot> get slots => _slots;
  List<ClassStudent> get students => _students;
  ClassSlot? get selectedSlot => _selectedSlot;
  int get selectedCount => _selectedCodes.length;
  bool get isSaving => _isSaving;

  bool isSelected(ClassStudent student) {
    return _selectedCodes.contains(student.code);
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      _slots = await _getClasses(DateTime.now());
      _status = ViewStatus.success;
      if (_slots.isNotEmpty) {
        await selectSlot(_slots.first);
        return;
      }
    } catch (_) {
      _status = ViewStatus.failure;
    }
    notifyListeners();
  }

  Future<void> selectSlot(ClassSlot slot) async {
    _selectedSlot = slot;
    _selectedCodes.clear();
    _students = const [];
    _studentsStatus = ViewStatus.loading;
    notifyListeners();

    try {
      _students = await _getClassStudents(slot);
      _studentsStatus = ViewStatus.success;
    } catch (_) {
      _studentsStatus = ViewStatus.failure;
    }
    notifyListeners();
  }

  Future<void> reloadStudents() {
    final slot = _selectedSlot;
    if (slot == null) return Future.value();
    return selectSlot(slot);
  }

  void toggle(ClassStudent student) {
    if (!_selectedCodes.remove(student.code)) {
      _selectedCodes.add(student.code);
    }
    notifyListeners();
  }

  Future<bool> submit(String description) async {
    final slot = _selectedSlot;
    if (slot == null || _selectedCodes.isEmpty || _isSaving) return false;

    _isSaving = true;
    notifyListeners();

    var saved = true;
    try {
      await _registerMissingTask(
        slot: slot,
        description: description,
        studentCodes: _selectedCodes.toList(),
      );
      _selectedCodes.clear();
    } catch (_) {
      saved = false;
    }
    _isSaving = false;
    notifyListeners();
    return saved;
  }
}
