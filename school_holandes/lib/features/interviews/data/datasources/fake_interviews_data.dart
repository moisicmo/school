import 'package:school_holandes/features/parent/data/datasources/fake_parent_data.dart';

class FakeInterviewsData {
  const FakeInterviewsData._();

  static const latency = Duration(milliseconds: 400);

  static const proposedId = 'interview-proposed';
  static const confirmedId = 'interview-confirmed';
  static const pastId = 'interview-past';

  static const confirmedStatus = 'CONFIRMADA';
  static const rescheduleStatus = 'REPROGRAMACION_PEDIDA';

  static List<Map<String, dynamic>> interviews(
    DateTime now,
    Map<String, String> statusOverrides,
  ) {
    return [
      _interview(
        id: proposedId,
        teacher: 'Carla Mendoza',
        studentCode: FakeParentData.diegoCode,
        studentName: 'Diego',
        status: statusOverrides[proposedId] ?? 'PROPUESTA',
        reason: 'Seguimiento de la asistencia de Diego en Matemática.',
        date: _day(now, 2),
        time: '15:00',
        place: 'Sala de profesores',
      ),
      _interview(
        id: confirmedId,
        teacher: 'Jorge Vargas',
        studentCode: FakeParentData.sofiaCode,
        studentName: 'Sofía',
        status: statusOverrides[confirmedId] ?? confirmedStatus,
        reason: 'Avance del proyecto de Física.',
        date: _day(now, 4),
        time: '16:30',
        place: 'Aula 12',
      ),
      _interview(
        id: pastId,
        teacher: 'Carla Mendoza',
        studentCode: FakeParentData.sofiaCode,
        studentName: 'Sofía',
        status: confirmedStatus,
        reason: 'Revisión de notas del bimestre.',
        date: _day(now, -26),
        time: '15:30',
        place: 'Sala de profesores',
      ),
    ];
  }

  static Map<String, dynamic> _interview({
    required String id,
    required String teacher,
    required int studentCode,
    required String studentName,
    required String status,
    required String reason,
    required String date,
    required String time,
    required String place,
  }) {
    return {
      'id': id,
      'profesor': teacher,
      'alumno': {
        'codigo': studentCode,
        'nombres': studentName,
        'apellidos': 'Gutiérrez Mamani',
      },
      'origen': 'PROFESOR',
      'estado': status,
      'motivo': reason,
      'fecha': date,
      'hora': time,
      'lugar': place,
    };
  }

  static String _day(DateTime now, int offset) {
    final day = DateTime(now.year, now.month, now.day + offset);
    final month = day.month.toString().padLeft(2, '0');
    final dayOfMonth = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$dayOfMonth';
  }
}
