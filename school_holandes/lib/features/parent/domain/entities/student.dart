class Student {
  const Student({
    required this.code,
    required this.firstName,
    required this.lastName,
    required this.grade,
    required this.unreadNotices,
  });

  final int code;
  final String firstName;
  final String lastName;
  final String grade;
  final int unreadNotices;

  String get initials => '${firstName[0]}${lastName[0]}'.toUpperCase();
}
