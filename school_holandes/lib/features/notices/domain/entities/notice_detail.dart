import 'package:school_holandes/features/notices/domain/entities/notice_delivery.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_incident.dart';

class NoticeDetail {
  const NoticeDetail({
    required this.title,
    required this.message,
    required this.date,
    required this.incidents,
    required this.deliveries,
    this.corrections = const [],
  });

  final String title;
  final String message;
  final List<String> corrections;

  final DateTime date;
  final List<NoticeIncident> incidents;
  final List<NoticeDelivery> deliveries;
}
