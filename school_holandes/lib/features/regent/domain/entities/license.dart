class License {
  const License({
    required this.id,
    required this.studentName,
    required this.from,
    required this.to,
    required this.reason,
  });

  final String id;
  final String studentName;
  final DateTime from;
  final DateTime to;
  final String reason;
}
