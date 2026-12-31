import 'package:school_holandes/features/teacher/domain/entities/attendance_roster.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_submission.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_student.dart';
import 'package:school_holandes/features/teacher/domain/entities/correction_request.dart';
import 'package:school_holandes/features/teacher/domain/entities/taken_list.dart';
import 'package:school_holandes/features/teacher/domain/entities/teacher_profile.dart';

abstract class TeacherRepository {
  Future<List<ClassSlot>> getClasses(DateTime date);

  Future<AttendanceRoster> getRoster(ClassSlot slot);

  Future<void> submitAttendance(AttendanceSubmission submission);

  Future<TakenList> getTakenList(String listId);

  Future<void> correctRecord(CorrectionRequest request);

  Future<List<ClassStudent>> getClassStudents(ClassSlot slot);

  Future<void> registerMissingTask({
    required ClassSlot slot,
    required String description,
    required List<int> studentCodes,
  });

  Future<TeacherProfile> getProfile();
}
