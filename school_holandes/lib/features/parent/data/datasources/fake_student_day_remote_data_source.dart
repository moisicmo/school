import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/features/parent/data/datasources/fake_parent_data.dart';
import 'package:school_holandes/features/parent/data/datasources/student_day_remote_data_source.dart';
import 'package:school_holandes/features/parent/data/models/student_day_model.dart';
import 'package:school_holandes/features/parent/domain/entities/student_day.dart';

class FakeStudentDayRemoteDataSource implements StudentDayRemoteDataSource {
  const FakeStudentDayRemoteDataSource();

  @override
  Future<StudentDay?> getStudentDay(int studentCode) async {
    await Future<void>.delayed(FakeParentData.latency);
    final json = FakeParentData.studentDay(studentCode, DateTime.now());
    if (json == null) {
      throw const ApiException(type: ApiErrorType.notFound);
    }
    return StudentDayModel.fromJson(json);
  }
}
