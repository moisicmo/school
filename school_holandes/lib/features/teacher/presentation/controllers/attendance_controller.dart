import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/utils/uuid_generator.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_mark.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_submission.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/domain/entities/roster_student.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_roster_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/submit_attendance_use_case.dart';

class AttendanceController extends SafeChangeNotifier {
  AttendanceController({
    required this._getRoster,
    required this._submitAttendance,
    required this.slot,
  });

  final GetRosterUseCase _getRoster;
  final SubmitAttendanceUseCase _submitAttendance;
  final ClassSlot slot;
  final String _submissionId = UuidGenerator.v4();

  ViewStatus _status = ViewStatus.loading;
  List<RosterStudent> _students = const [];
  final Map<int, AttendanceMark> _marks = {};
  bool _isSaving = false;
  String? _errorMessage;

  ViewStatus get status => _status;
  List<RosterStudent> get students => _students;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  AttendanceMark markOf(RosterStudent student) {
    return _marks[student.code] ?? student.mark;
  }

  bool get hasChanges {
    return _students.any((student) => markOf(student) != student.mark);
  }

  int get absences => _count(AttendanceMark.absent);
  int get delays => _count(AttendanceMark.late);

  int _count(AttendanceMark mark) {
    return _students.where((student) => markOf(student) == mark).length;
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      final roster = await _getRoster(slot);
      _students = roster.students;
      _marks.clear();
      _status = ViewStatus.success;
    } catch (_) {
      _status = ViewStatus.failure;
    }
    notifyListeners();
  }

  void setMark(RosterStudent student, AttendanceMark mark) {
    if (student.hasLicense) return;
    _marks[student.code] = mark;
    notifyListeners();
  }

  void markAllPresent() {
    for (final student in _students) {
      if (student.hasLicense) continue;
      _marks[student.code] = AttendanceMark.present;
    }
    notifyListeners();
  }

  Future<bool> save() async {
    if (_isSaving) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    var saved = true;
    try {
      await _submitAttendance(
        AttendanceSubmission(
          id: _submissionId,
          scheduleId: slot.scheduleId,
          date: slot.date,
          takenAt: DateTime.now(),
          marks: {
            for (final student in _students) student.code: markOf(student),
          },
        ),
      );
    } on ApiException catch (error) {
      saved = false;
      _errorMessage = error.code == ApiErrorCodes.listAlreadyTaken
          ? AppStrings.listAlreadyTaken
          : AppStrings.attendanceSaveFailed;
    } catch (_) {
      saved = false;
      _errorMessage = AppStrings.attendanceSaveFailed;
    }
    _isSaving = false;
    notifyListeners();
    return saved;
  }
}
