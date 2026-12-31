import 'package:school_holandes/core/network/api_error_codes.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/features/teacher/data/datasources/fake_teacher_data.dart';
import 'package:school_holandes/features/teacher/data/datasources/teacher_remote_data_source.dart';
import 'package:school_holandes/features/teacher/data/models/class_slot_model.dart';
import 'package:school_holandes/features/teacher/data/models/roster_student_model.dart';
import 'package:school_holandes/features/teacher/data/models/taken_list_model.dart';
import 'package:school_holandes/features/teacher/data/models/teacher_assignment_model.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_roster.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_submission.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/domain/entities/correction_request.dart';
import 'package:school_holandes/features/teacher/domain/entities/missing_task_request.dart';
import 'package:school_holandes/features/teacher/domain/entities/taken_list.dart';
import 'package:school_holandes/features/teacher/domain/entities/teacher_assignment.dart';
import 'package:school_holandes/features/teacher/domain/entities/teacher_profile.dart';

class FakeTeacherRemoteDataSource implements TeacherRemoteDataSource {
  FakeTeacherRemoteDataSource() {
    final now = DateTime.now();
    for (final id in FakeTeacherData.initiallyTakenIds()) {
      _lists[id] = FakeTeacherData.takenList(
        scheduleId: id,
        registeredAt: FakeTeacherData.initialRegisteredAt(id, now),
        marks: FakeTeacherData.initialMarks(id),
      );
    }
  }

  final Map<String, Map<String, dynamic>> _lists = {};

  @override
  Future<List<ClassSlot>> getClasses(DateTime date) async {
    await _wait();
    return [
      for (final id in FakeTeacherData.scheduleIds())
        ClassSlotModel.fromJson(
          FakeTeacherData.classEntry(id, _lists.containsKey(id)),
          date,
        ),
    ];
  }

  @override
  Future<AttendanceRoster> getRoster(ClassSlot slot) async {
    await _wait();
    if (_lists.containsKey(slot.scheduleId)) {
      throw const ApiException(
        type: ApiErrorType.conflict,
        code: ApiErrorCodes.listAlreadyTaken,
      );
    }
    final json = FakeTeacherData.preload(slot.scheduleId);
    final students = (json['alumnos'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(RosterStudentModel.fromJson)
        .toList();
    return AttendanceRoster(students: students);
  }

  @override
  Future<void> submitAttendance(AttendanceSubmission submission) async {
    await _wait();
    if (_lists.containsKey(submission.scheduleId)) {
      throw const ApiException(
        type: ApiErrorType.conflict,
        code: ApiErrorCodes.listAlreadyTaken,
      );
    }
    _lists[submission.scheduleId] = FakeTeacherData.takenList(
      scheduleId: submission.scheduleId,
      registeredAt: submission.takenAt,
      marks: {
        for (final entry in submission.marks.entries)
          entry.key: entry.value.code,
      },
    );
  }

  @override
  Future<TakenList> getTakenList(String listId) async {
    await _wait();
    final json = _lists.values.firstWhere((list) => list['id'] == listId);
    return TakenListModel.fromJson(json);
  }

  @override
  Future<void> correctRecord(CorrectionRequest request) async {
    await _wait();
    for (final list in _lists.values) {
      final records = list['registros'] as List<dynamic>;
      for (final record in records.cast<Map<String, dynamic>>()) {
        if (record['id'] != request.recordId) continue;
        if (record['marca'] == request.newMark.code) {
          throw const ApiException(
            type: ApiErrorType.server,
            code: ApiErrorCodes.sameMark,
          );
        }
        record['marca'] = request.newMark.code;
        return;
      }
    }
  }

  @override
  Future<List<TeacherAssignment>> getAssignments() async {
    await _wait();
    return FakeTeacherData.assignments
        .map(TeacherAssignmentModel.fromJson)
        .toList();
  }

  @override
  Future<void> registerMissingTask(MissingTaskRequest request) async {
    await _wait();
    if (request.studentCodes.isEmpty) {
      throw const ApiException(
        type: ApiErrorType.server,
        code: ApiErrorCodes.noStudents,
      );
    }
  }

  @override
  Future<TeacherProfile> getProfile() async {
    final assignments = await getAssignments();
    return TeacherProfile(
      fullName: FakeTeacherData.teacherName,
      email: FakeTeacherData.teacherEmail,
      assignments: assignments,
    );
  }

  Future<void> _wait() => Future<void>.delayed(FakeTeacherData.latency);
}
