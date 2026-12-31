import 'package:school_holandes/features/auth/domain/entities/open_session.dart';

class DeviceLimitException implements Exception {
  const DeviceLimitException(this.sessions);

  final List<OpenSession> sessions;
}
