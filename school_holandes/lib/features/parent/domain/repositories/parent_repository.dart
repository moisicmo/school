import 'package:school_holandes/features/parent/domain/entities/parent_overview.dart';
import 'package:school_holandes/features/parent/domain/entities/student_day.dart';

abstract class ParentRepository {
  Future<ParentOverview> getOverview();

  Future<StudentDay?> getStudentDay(int studentCode);
}
