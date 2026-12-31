import 'package:school_holandes/features/parent/domain/entities/student_day.dart';

abstract class StudentDayRemoteDataSource {
  Future<StudentDay?> getStudentDay(int studentCode);
}
