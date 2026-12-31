import 'package:school_holandes/features/notices/domain/entities/notice_delivery.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_incident.dart';

class NoticeDetail {
  const NoticeDetail({
    required this.date,
    required this.incidents,
    required this.deliveries,
  });

  final DateTime date;
  final List<NoticeIncident> incidents;
  final List<NoticeDelivery> deliveries;
}
