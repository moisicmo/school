import 'package:school_holandes/core/utils/api_date.dart';
import 'package:school_holandes/features/teacher/domain/entities/missing_task_request.dart';

class MissingTaskRequestModel {
  const MissingTaskRequestModel._();

  static Map<String, dynamic> toJson(MissingTaskRequest request) {
    return {
      _parallelKey: request.parallelId,
      _subjectKey: request.subjectId,
      _dateKey: ApiDate.format(request.date),
      _descriptionKey: request.description,
      _studentsKey: request.studentCodes,
    };
  }

  static const _parallelKey = 'paraleloId';
  static const _subjectKey = 'materiaId';
  static const _dateKey = 'fecha';
  static const _descriptionKey = 'descripcion';
  static const _studentsKey = 'alumnoIds';
}
