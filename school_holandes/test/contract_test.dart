import 'package:flutter_test/flutter_test.dart';
import 'package:school_holandes/features/communications/data/models/communication_model.dart';
import 'package:school_holandes/features/notices/data/models/notice_detail_model.dart';
import 'package:school_holandes/features/notices/data/models/notice_model.dart';
import 'package:school_holandes/features/teacher/data/models/class_slot_model.dart';
import 'package:school_holandes/features/teacher/data/models/teacher_assignment_model.dart';

const _uuid = '3f2b8c1e-0000-4000-8000-000000000001';
const _instant = '2026-12-30T13:00:00Z';

void main() {
  test('reads the uuid identifiers of the contract', () {
    final slot = ClassSlotModel.fromJson({
      'horarioClaseId': _uuid,
      'bloque': {'horaInicio': '08:00', 'horaFin': '08:45'},
      'paralelo': '1.º A',
      'materia': 'Física',
      'estado': 'PENDIENTE',
      'listaId': null,
    }, DateTime(2026, 12, 30));
    final assignment = TeacherAssignmentModel.fromJson({
      'paraleloId': _uuid,
      'paralelo': '1.º A',
      'materiaId': _uuid,
      'materia': 'Física',
    });

    expect(slot.scheduleId, _uuid);
    expect(assignment.parallelId, _uuid);
    expect(assignment.subjectId, _uuid);
  });

  test('shows server instants in local time', () {
    final notice = NoticeModel.fromJson({
      'id': _uuid,
      'titulo': 'Aviso',
      'texto': 'Texto',
      'leido': false,
      'creadoEn': _instant,
    }, studentCode: 1);
    final communication = CommunicationModel.fromJson({
      'id': _uuid,
      'titulo': 'Comunicado',
      'texto': 'Texto',
      'emisor': 'Dirección',
      'enviadoEn': _instant,
    });

    expect(notice.createdAt.isUtc, isFalse);
    expect(communication.sentAt.isUtc, isFalse);
  });

  test('reads a notice detail that only has the contract fields', () {
    final detail = NoticeDetailModel.fromJson({
      'id': _uuid,
      'titulo': 'Aviso',
      'texto': 'Texto',
      'fechaEvento': '2026-12-30',
      'correcciones': [
        {'texto': 'Corregido'},
      ],
    });

    expect(detail.incidents, isEmpty);
    expect(detail.deliveries, isEmpty);
    expect(detail.corrections, ['Corregido']);
  });
}
