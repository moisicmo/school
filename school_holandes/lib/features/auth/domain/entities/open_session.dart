class OpenSession {
  const OpenSession({
    required this.id,
    required this.description,
    required this.lastUsedAt,
  });

  final String id;
  final String description;
  final DateTime lastUsedAt;
}
