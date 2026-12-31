import 'package:school_holandes/features/parent/data/datasources/fake_parent_data.dart';

class FakeCommunicationsData {
  const FakeCommunicationsData._();

  static const latency = Duration(milliseconds: 400);

  static const scienceFairId = 'communication-science-fair';
  static const examMaterialsId = 'communication-exam-materials';
  static const scheduleId = 'communication-schedule';

  static List<Map<String, dynamic>> communications(
    DateTime now,
    Set<String> confirmedIds,
  ) {
    return [
      _communication(
        id: scienceFairId,
        title: 'Feria de ciencias 2026',
        text:
            'El miércoles 16 de diciembre se realizará la feria de ciencias '
            'en el patio principal. Los estudiantes deben llegar a las 08:00 '
            'con uniforme de gala y su proyecto armado.',
        sender: 'Dirección · 1.º Secundaria',
        sentAt: _at(now, 0, 9, 10),
        confirmed: confirmedIds.contains(scienceFairId),
        students: [_diego],
      ),
      _communication(
        id: examMaterialsId,
        title: 'Materiales para el examen final',
        text: 'Traer calculadora, regla y compás para el examen final.',
        sender: 'Carla Mendoza · Matemática',
        sentAt: _at(now, -1, 17, 40),
        confirmed: true,
        students: [_sofia],
      ),
      _communication(
        id: scheduleId,
        title: 'Horario de la última semana de clases',
        text: 'La última semana las clases terminan a las 12:00.',
        sender: 'Dirección · Todo el colegio',
        sentAt: _at(now, -6, 19, 30),
        confirmed: true,
        students: [_sofia, _diego],
      ),
    ];
  }

  static const _sofia = <String, dynamic>{
    'codigo': FakeParentData.sofiaCode,
    'nombres': 'Sofía',
    'apellidos': 'Gutiérrez Mamani',
  };

  static const _diego = <String, dynamic>{
    'codigo': FakeParentData.diegoCode,
    'nombres': 'Diego',
    'apellidos': 'Gutiérrez Mamani',
  };

  static Map<String, dynamic> _communication({
    required String id,
    required String title,
    required String text,
    required String sender,
    required DateTime sentAt,
    required bool confirmed,
    required List<Map<String, dynamic>> students,
  }) {
    return {
      'id': id,
      'titulo': title,
      'texto': text,
      'emisor': sender,
      'enviadoEn': sentAt.toIso8601String(),
      'requiereConfirmacion': true,
      'abierto': true,
      'confirmado': confirmed,
      'alumnos': students,
      'adjuntos': const <Map<String, dynamic>>[],
    };
  }

  static DateTime _at(DateTime now, int dayOffset, int hour, int minute) {
    return DateTime(now.year, now.month, now.day + dayOffset, hour, minute);
  }
}
