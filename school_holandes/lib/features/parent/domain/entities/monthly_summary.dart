class MonthlySummary {
  const MonthlySummary({
    required this.absences,
    required this.delays,
    required this.pendingTasks,
  });

  final int absences;
  final int delays;
  final int pendingTasks;
}
