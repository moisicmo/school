import 'package:school_holandes/features/notices/domain/entities/notice_delivery.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_detail.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_incident.dart';
import 'package:school_holandes/features/parent/data/datasources/fake_parent_data.dart';
import 'package:school_holandes/features/parent/domain/entities/attendance_status.dart';

class FakeNoticesData {
  const FakeNoticesData._();

  static const latency = Duration(milliseconds: 400);

  static const dailySummaryId = 'notice-daily-summary';

  static Map<int, List<Map<String, dynamic>>> noticesByStudent(DateTime now) {
    return {
      FakeParentData.sofiaCode: [
        _notice(
          id: 'notice-correction',
          category: 'CORRECCION',
          incidentType: 'FALTA',
          title: 'Corrección: Sofía',
          text: 'La falta del mar 8 dic en Matemática fue corregida a presente.',
          createdAt: _at(now, 0, 8, 12),
          isRead: false,
        ),
        _notice(
          id: 'notice-delay',
          category: 'INCIDENCIA',
          incidentType: 'ATRASO',
          title: 'Atraso de Sofía',
          text: 'Llegó tarde a Inglés (clase de las 08:00).',
          createdAt: _at(now, -1, 8, 14),
          isRead: true,
        ),
      ],
      FakeParentData.diegoCode: [
        _notice(
          id: dailySummaryId,
          category: 'INCIDENCIA',
          incidentType: 'FALTA',
          title: 'Resumen del día de Diego',
          text: '2 incidencias hoy: faltas en Matemática (09:45 y 10:30).',
          createdAt: _at(now, 0, 10, 36),
          isRead: false,
          isSummary: true,
        ),
        _notice(
          id: 'notice-missing-task',
          category: 'INCIDENCIA',
          incidentType: 'TAREA_NO_HECHA',
          title: 'Tarea no hecha: Diego',
          text: 'Física · Informe de laboratorio no entregado.',
          createdAt: _at(now, -1, 17, 40),
          isRead: true,
        ),
      ],
    };
  }

  static NoticeDetail? detail(String noticeId, DateTime now) {
    if (noticeId != dailySummaryId) return null;

    return NoticeDetail(
      date: now,
      incidents: [
        NoticeIncident(
          status: AttendanceStatus.absent,
          subject: 'Matemática',
          blockStart: '09:45',
          blockEnd: '10:30',
          registeredBy: 'Carla Mendoza',
          registeredAt: _at(now, 0, 9, 52),
        ),
        NoticeIncident(
          status: AttendanceStatus.absent,
          subject: 'Matemática',
          blockStart: '10:30',
          blockEnd: '11:15',
          registeredBy: 'Carla Mendoza',
          registeredAt: _at(now, 0, 10, 36),
        ),
      ],
      deliveries: [
        NoticeDelivery(
          channel: DeliveryChannel.push,
          sentAt: _at(now, 0, 10, 36),
        ),
        NoticeDelivery(
          channel: DeliveryChannel.email,
          sentAt: _at(now, 0, 10, 36),
        ),
      ],
    );
  }

  static Map<String, dynamic> _notice({
    required String id,
    required String category,
    required String incidentType,
    required String title,
    required String text,
    required DateTime createdAt,
    required bool isRead,
    bool isSummary = false,
  }) {
    return {
      'id': id,
      'categoria': category,
      'tipoIncidencia': incidentType,
      'titulo': title,
      'texto': text,
      'esResumen': isSummary,
      'fechaEvento': createdAt.toIso8601String().split('T').first,
      'creadoEn': createdAt.toIso8601String(),
      'leido': isRead,
      'avisoOriginalId': null,
    };
  }

  static DateTime _at(DateTime now, int dayOffset, int hour, int minute) {
    return DateTime(now.year, now.month, now.day + dayOffset, hour, minute);
  }
}
