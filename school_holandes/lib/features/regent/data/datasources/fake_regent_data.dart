import 'package:school_holandes/core/utils/api_date.dart';

class FakeRegentData {
  const FakeRegentData._();

  static const latency = Duration(milliseconds: 600);
  static const studentWithAbsence = 3;
  static const absenceRecordId = 'fake-record-absence';

  static Map<String, dynamic> controlBoard() {
    return {
      'paralelos': [
        {
          'paraleloId': 'p1',
          'nombre': '1.º Secundaria A',
          'estado': 'TOMADA',
          'faltantes': [
            {'registroId': 'r1', 'codigo': 3},
          ],
        },
        {
          'paraleloId': 'p2',
          'nombre': '1.º Secundaria B',
          'estado': 'TOMADA',
          'faltantes': [],
        },
        {
          'paraleloId': 'p3',
          'nombre': '5.º Primaria A',
          'estado': 'PENDIENTE',
          'faltantes': [],
        },
        {
          'paraleloId': 'p4',
          'nombre': '2.º Secundaria A',
          'estado': 'PENDIENTE',
          'faltantes': [],
        },
      ],
    };
  }

  static const students = [
    {'codigo': 1, 'nombres': 'Renata', 'apellidos': 'Paz', 'paralelo': '1.º Secundaria A'},
    {'codigo': 2, 'nombres': 'Mateo', 'apellidos': 'Flores', 'paralelo': '1.º Secundaria A'},
    {'codigo': 3, 'nombres': 'Diego', 'apellidos': 'Gutiérrez', 'paralelo': '1.º Secundaria A'},
    {'codigo': 4, 'nombres': 'Camila', 'apellidos': 'Mamani', 'paralelo': '1.º Secundaria B'},
    {'codigo': 5, 'nombres': 'Andrés', 'apellidos': 'Suárez', 'paralelo': '5.º Primaria A'},
  ];

  static Map<String, dynamic> studentJson(Map<String, Object> student) {
    return {
      'codigo': student['codigo'],
      'nombres': student['nombres'],
      'apellidos': student['apellidos'],
      'matriculaActual': {'paralelo': student['paralelo']},
    };
  }

  static Map<String, dynamic> license({
    required String id,
    required Map<String, Object> student,
    required DateTime from,
    required DateTime to,
    required String reason,
  }) {
    return {
      'id': id,
      'alumno': {
        'codigo': student['codigo'],
        'nombres': student['nombres'],
        'apellidos': student['apellidos'],
      },
      'fechaDesde': ApiDate.format(from),
      'fechaHasta': ApiDate.format(to),
      'motivo': reason,
    };
  }
}
