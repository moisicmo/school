import 'package:school_holandes/features/notices/domain/entities/incident_type.dart';
import 'package:school_holandes/features/notices/domain/entities/notice.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_category.dart';

class NoticeModel extends Notice {
  const NoticeModel({
    required super.id,
    required super.studentCode,
    required super.category,
    required super.title,
    required super.message,
    required super.isSummary,
    required super.createdAt,
    required super.isRead,
    super.incidentType,
  });

  factory NoticeModel.fromJson(
    Map<String, dynamic> json, {
    required int studentCode,
  }) {
    return NoticeModel(
      id: json[_idKey] as String,
      studentCode: studentCode,
      category: _categories[json[_categoryKey]] ?? NoticeCategory.incident,
      incidentType: _incidentTypes[json[_incidentTypeKey]],
      title: json[_titleKey] as String,
      message: json[_messageKey] as String,
      isSummary: json[_isSummaryKey] as bool? ?? false,
      createdAt: DateTime.parse(json[_createdAtKey] as String).toLocal(),
      isRead: json[_isReadKey] as bool,
    );
  }

  static const _idKey = 'id';
  static const _categoryKey = 'categoria';
  static const _incidentTypeKey = 'tipoIncidencia';
  static const _titleKey = 'titulo';
  static const _messageKey = 'texto';
  static const _isSummaryKey = 'esResumen';
  static const _createdAtKey = 'creadoEn';
  static const _isReadKey = 'leido';

  static const _categories = {
    'INCIDENCIA': NoticeCategory.incident,
    'CORRECCION': NoticeCategory.correction,
    'COMUNICADO': NoticeCategory.communication,
    'ENTREVISTA': NoticeCategory.interview,
    'OBSERVACION': NoticeCategory.observation,
  };

  static const _incidentTypes = {
    'FALTA': IncidentType.absence,
    'ATRASO': IncidentType.delay,
    'LICENCIA': IncidentType.license,
    'FALTANTE_DIA': IncidentType.missingDay,
    'TAREA_NO_HECHA': IncidentType.missingTask,
    'LLAMADA_ATENCION': IncidentType.reprimand,
    'FELICITACION': IncidentType.congratulation,
    'PRESENTE': IncidentType.present,
  };
}
