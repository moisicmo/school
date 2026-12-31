class MissingTaskRequest {
  const MissingTaskRequest({
    required this.parallelId,
    required this.subjectId,
    required this.date,
    required this.description,
    required this.studentCodes,
  });

  final int parallelId;
  final int subjectId;
  final DateTime date;
  final String description;
  final List<int> studentCodes;
}
