import 'package:school_holandes/features/teacher/domain/entities/teacher_assignment.dart';

class TeacherAssignmentModel extends TeacherAssignment {
  const TeacherAssignmentModel({
    required super.parallelId,
    required super.parallel,
    required super.subjectId,
    required super.subject,
  });

  factory TeacherAssignmentModel.fromJson(Map<String, dynamic> json) {
    return TeacherAssignmentModel(
      parallelId: json[_parallelIdKey] as int,
      parallel: json[_parallelKey] as String,
      subjectId: json[_subjectIdKey] as int,
      subject: json[_subjectKey] as String,
    );
  }

  static const _parallelIdKey = 'paraleloId';
  static const _parallelKey = 'paralelo';
  static const _subjectIdKey = 'materiaId';
  static const _subjectKey = 'materia';
}
