import 'package:school_holandes/features/notices/domain/entities/notice_delivery.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_detail.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_incident.dart';
import 'package:school_holandes/features/parent/data/models/student_day_model.dart';

class NoticeDetailModel extends NoticeDetail {
  const NoticeDetailModel({
    required super.title,
    required super.message,
    required super.date,
    required super.incidents,
    required super.deliveries,
    super.corrections,
  });

  factory NoticeDetailModel.fromJson(Map<String, dynamic> json) {
    final date = json[_eventDateKey] ?? json[_createdAtKey];

    return NoticeDetailModel(
      title: json[_titleKey] as String,
      message: json[_messageKey] as String,
      date: DateTime.parse(date as String).toLocal(),
      incidents: _list(json, _incidentsKey).map(_incidentFromJson).toList(),
      deliveries: _list(json, _deliveriesKey).map(_deliveryFromJson).toList(),
      corrections: [
        for (final item in _list(json, _correctionsKey))
          item[_messageKey] as String,
      ],
    );
  }

  static Iterable<Map<String, dynamic>> _list(
    Map<String, dynamic> json,
    String key,
  ) {
    return (json[key] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  static NoticeIncident _incidentFromJson(Map<String, dynamic> json) {
    return NoticeIncident(
      status: StudentDayModel.statusFromMark(json[_markKey] as String),
      subject: json[_subjectKey] as String,
      blockStart: json[_startKey] as String,
      blockEnd: json[_endKey] as String,
      registeredBy: json[_registeredByKey] as String,
      registeredAt: DateTime.parse(json[_registeredAtKey] as String).toLocal(),
    );
  }

  static NoticeDelivery _deliveryFromJson(Map<String, dynamic> json) {
    return NoticeDelivery(
      channel: json[_channelKey] == _emailChannel
          ? DeliveryChannel.email
          : DeliveryChannel.push,
      sentAt: DateTime.parse(json[_sentAtKey] as String).toLocal(),
    );
  }

  static const _titleKey = 'titulo';
  static const _messageKey = 'texto';
  static const _eventDateKey = 'fechaEvento';
  static const _createdAtKey = 'creadoEn';
  static const _correctionsKey = 'correcciones';
  static const _incidentsKey = 'incidencias';
  static const _deliveriesKey = 'entregas';
  static const _markKey = 'marca';
  static const _subjectKey = 'materia';
  static const _startKey = 'horaInicio';
  static const _endKey = 'horaFin';
  static const _registeredByKey = 'registradaPor';
  static const _registeredAtKey = 'registradaEn';
  static const _channelKey = 'canal';
  static const _sentAtKey = 'enviadoEn';
  static const _emailChannel = 'CORREO';
}
