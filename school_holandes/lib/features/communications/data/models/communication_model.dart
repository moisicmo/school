import 'package:school_holandes/features/communications/domain/entities/communication.dart';
import 'package:school_holandes/features/communications/domain/entities/communication_recipient.dart';

class CommunicationModel extends Communication {
  const CommunicationModel({
    required super.id,
    required super.title,
    required super.message,
    required super.sender,
    required super.sentAt,
    required super.requiresConfirmation,
    required super.isConfirmed,
    required super.recipients,
  });

  factory CommunicationModel.fromJson(Map<String, dynamic> json) {
    final students = json[_studentsKey] as List<dynamic>? ?? const [];
    return CommunicationModel(
      id: json[_idKey] as String,
      title: json[_titleKey] as String,
      message: json[_messageKey] as String,
      sender: json[_senderKey] as String,
      sentAt: DateTime.parse(json[_sentAtKey] as String).toLocal(),
      requiresConfirmation: json[_requiresConfirmationKey] as bool? ?? false,
      isConfirmed: json[_confirmedKey] as bool? ?? false,
      recipients: students
          .cast<Map<String, dynamic>>()
          .map(
            (student) => CommunicationRecipient(
              code: (student[_codeKey] as num).toInt(),
              firstName: student[_firstNameKey] as String,
              lastName: student[_lastNameKey] as String,
            ),
          )
          .toList(),
    );
  }

  static const _idKey = 'id';
  static const _titleKey = 'titulo';
  static const _messageKey = 'texto';
  static const _senderKey = 'emisor';
  static const _sentAtKey = 'enviadoEn';
  static const _requiresConfirmationKey = 'requiereConfirmacion';
  static const _confirmedKey = 'confirmado';
  static const _studentsKey = 'alumnos';
  static const _codeKey = 'codigo';
  static const _firstNameKey = 'nombres';
  static const _lastNameKey = 'apellidos';
}
