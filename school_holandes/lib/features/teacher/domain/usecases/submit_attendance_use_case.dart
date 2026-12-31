import 'package:school_holandes/features/teacher/domain/repositories/teacher_repository.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_submission.dart';

class SubmitAttendanceUseCase {
  const SubmitAttendanceUseCase(this._repository);

  final TeacherRepository _repository;

  Future<void> call(AttendanceSubmission submission) {
    return _repository.submitAttendance(submission);
  }
}
