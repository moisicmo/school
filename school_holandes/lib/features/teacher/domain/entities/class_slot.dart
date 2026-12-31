class ClassSlot {
  const ClassSlot({
    required this.scheduleId,
    required this.startTime,
    required this.endTime,
    required this.parallel,
    required this.subject,
    required this.date,
    this.listId,
  });

  final String scheduleId;
  final String startTime;
  final String endTime;
  final String parallel;
  final String subject;
  final DateTime date;
  final String? listId;

  bool get isTaken => listId != null;

  String get title => '$subject · $parallel';
}
