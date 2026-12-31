import 'package:school_holandes/features/notices/domain/entities/incident_type.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_category.dart';

class Notice {
  const Notice({
    required this.id,
    required this.studentCode,
    required this.category,
    required this.title,
    required this.message,
    required this.isSummary,
    required this.createdAt,
    required this.isRead,
    this.incidentType,
  });

  final String id;
  final int studentCode;
  final NoticeCategory category;
  final IncidentType? incidentType;
  final String title;
  final String message;
  final bool isSummary;
  final DateTime createdAt;
  final bool isRead;

  bool get isNew => !isRead;
  bool get hasDetail => isSummary;

  Notice markedRead() {
    return Notice(
      id: id,
      studentCode: studentCode,
      category: category,
      title: title,
      message: message,
      isSummary: isSummary,
      createdAt: createdAt,
      isRead: true,
      incidentType: incidentType,
    );
  }
}
