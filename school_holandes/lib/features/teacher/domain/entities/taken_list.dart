import 'package:school_holandes/features/teacher/domain/entities/taken_record.dart';

class TakenList {
  const TakenList({
    required this.id,
    required this.parallel,
    required this.subject,
    required this.registeredAt,
    required this.records,
  });

  final String id;
  final String parallel;
  final String subject;
  final DateTime registeredAt;
  final List<TakenRecord> records;
}
