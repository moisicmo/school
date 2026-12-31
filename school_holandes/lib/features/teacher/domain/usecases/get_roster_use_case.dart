import 'package:school_holandes/features/teacher/domain/repositories/teacher_repository.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_roster.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';

class GetRosterUseCase {
  const GetRosterUseCase(this._repository);

  final TeacherRepository _repository;

  Future<AttendanceRoster> call(ClassSlot slot) {
    return _repository.getRoster(slot);
  }
}
