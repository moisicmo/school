class CommunicationRecipient {
  const CommunicationRecipient({
    required this.code,
    required this.firstName,
    required this.lastName,
  });

  final int code;
  final String firstName;
  final String lastName;

  String get initials {
    final first = firstName.isEmpty ? '' : firstName[0];
    final last = lastName.isEmpty ? '' : lastName[0];
    return '$first$last'.toUpperCase();
  }
}
