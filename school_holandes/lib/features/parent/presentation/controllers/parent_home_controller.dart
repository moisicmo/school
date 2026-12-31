import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/features/parent/domain/entities/parent_overview.dart';
import 'package:school_holandes/features/parent/domain/entities/student.dart';
import 'package:school_holandes/features/parent/domain/entities/student_day.dart';
import 'package:school_holandes/features/parent/domain/usecases/get_parent_overview_use_case.dart';
import 'package:school_holandes/features/parent/domain/usecases/get_student_day_use_case.dart';

class ParentHomeController extends SafeChangeNotifier {
  ParentHomeController({
    required this._getParentOverview,
    required this._getStudentDay,
  });

  final GetParentOverviewUseCase _getParentOverview;
  final GetStudentDayUseCase _getStudentDay;

  ViewStatus _status = ViewStatus.loading;
  bool _isDayLoading = false;
  ParentOverview? _overview;
  Student? _selectedStudent;
  StudentDay? _day;

  ViewStatus get status => _status;
  bool get isDayLoading => _isDayLoading;
  ParentOverview? get overview => _overview;
  Student? get selectedStudent => _selectedStudent;
  StudentDay? get day => _day;

  Future<void> load() async {
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      final overview = await _getParentOverview();
      _overview = overview;
      _selectedStudent = overview.students.isEmpty
          ? null
          : overview.students.first;
      final student = _selectedStudent;
      _day = student == null ? null : await _getStudentDay(student.code);
      _status = ViewStatus.success;
    } catch (_) {
      _status = ViewStatus.failure;
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_status == ViewStatus.failure) return load();
    if (_status == ViewStatus.loading || _isDayLoading) return;

    final selectedCode = _selectedStudent?.code;
    try {
      final overview = await _getParentOverview();
      final matches = overview.students.where((s) => s.code == selectedCode);
      final student = matches.isNotEmpty
          ? matches.first
          : overview.students.firstOrNull;
      final day = student == null ? null : await _getStudentDay(student.code);
      if (_selectedStudent?.code != selectedCode) return;
      _overview = overview;
      _selectedStudent = student;
      _day = day;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> selectStudent(Student student) async {
    if (student.code == _selectedStudent?.code) return;

    _selectedStudent = student;
    _isDayLoading = true;
    notifyListeners();

    try {
      final day = await _getStudentDay(student.code);
      if (_selectedStudent?.code != student.code) return;
      _day = day;
      _isDayLoading = false;
    } catch (_) {
      if (_selectedStudent?.code != student.code) return;
      _status = ViewStatus.failure;
      _isDayLoading = false;
    }
    notifyListeners();
  }
}
