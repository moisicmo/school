import 'package:school_holandes/features/parent/data/datasources/student_day_remote_data_source.dart';
import 'package:school_holandes/features/parent/domain/entities/student_day.dart';

class ApiStudentDayRemoteDataSource implements StudentDayRemoteDataSource {
  const ApiStudentDayRemoteDataSource();

  @override
  Future<StudentDay?> getStudentDay(int studentCode) async => null;
}
