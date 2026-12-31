import 'package:school_holandes/features/parent/domain/entities/class_session.dart';
import 'package:school_holandes/features/parent/domain/entities/monthly_summary.dart';

class StudentDay {
  const StudentDay({
    required this.date,
    required this.classes,
    required this.summary,
  });

  final DateTime date;
  final List<ClassSession> classes;
  final MonthlySummary summary;
}
