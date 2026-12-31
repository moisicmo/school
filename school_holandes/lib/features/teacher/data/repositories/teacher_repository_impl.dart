import 'package:school_holandes/features/teacher/data/datasources/teacher_remote_data_source.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_roster.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_submission.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_student.dart';
import 'package:school_holandes/features/teacher/domain/entities/correction_request.dart';
import 'package:school_holandes/features/teacher/domain/entities/missing_task_request.dart';
import 'package:school_holandes/features/teacher/domain/entities/taken_list.dart';
import 'package:school_holandes/features/teacher/domain/entities/teacher_profile.dart';
import 'package:school_holandes/features/teacher/domain/repositories/teacher_repository.dart';

class TeacherRepositoryImpl implements TeacherRepository {
  const TeacherRepositoryImpl(this._dataSource);

  final TeacherRemoteDataSource _dataSource;

  @override
  Future<List<ClassSlot>> getClasses(DateTime date) {
    return _dataSource.getClasses(date);
  }

  @override
  Future<AttendanceRoster> getRoster(ClassSlot slot) {
    return _dataSource.getRoster(slot);
  }

  @override
  Future<void> submitAttendance(AttendanceSubmission submission) {
    return _dataSource.submitAttendance(submission);
  }

  @override
  Future<TakenList> getTakenList(String listId) {
    return _dataSource.getTakenList(listId);
  }

  @override
  Future<void> correctRecord(CorrectionRequest request) {
    return _dataSource.correctRecord(request);
  }

  @override
  Future<List<ClassStudent>> getClassStudents(ClassSlot slot) async {
    final listId = slot.listId;
    if (listId != null) {
      final list = await _dataSource.getTakenList(listId);
      return [
        for (final record in list.records)
          ClassStudent(code: record.studentCode, fullName: record.studentName),
      ];
    }
    final roster = await _dataSource.getRoster(slot);
    return [
      for (final student in roster.students)
        ClassStudent(code: student.code, fullName: student.fullName),
    ];
  }

  @override
  Future<void> registerMissingTask({
    required ClassSlot slot,
    required String description,
    required List<int> studentCodes,
  }) async {
    final assignments = await _dataSource.getAssignments();
    final assignment = assignments.firstWhere(
      (item) => item.parallel == slot.parallel && item.subject == slot.subject,
    );
    return _dataSource.registerMissingTask(
      MissingTaskRequest(
        parallelId: assignment.parallelId,
        subjectId: assignment.subjectId,
        date: slot.date,
        description: description,
        studentCodes: studentCodes,
      ),
    );
  }

  @override
  Future<TeacherProfile> getProfile() => _dataSource.getProfile();
}
