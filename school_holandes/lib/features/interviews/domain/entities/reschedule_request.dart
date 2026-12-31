class RescheduleRequest {
  const RescheduleRequest({required this.suggestedAt, this.note});

  final DateTime suggestedAt;
  final String? note;
}
