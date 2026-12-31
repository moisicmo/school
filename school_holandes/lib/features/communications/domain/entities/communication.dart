import 'package:school_holandes/features/communications/domain/entities/communication_recipient.dart';

class Communication {
  const Communication({
    required this.id,
    required this.title,
    required this.message,
    required this.sender,
    required this.sentAt,
    required this.requiresConfirmation,
    required this.isConfirmed,
    required this.recipients,
  });

  final String id;
  final String title;
  final String message;
  final String sender;
  final DateTime sentAt;
  final bool requiresConfirmation;
  final bool isConfirmed;
  final List<CommunicationRecipient> recipients;

  bool get isPending => requiresConfirmation && !isConfirmed;
}
