import 'package:school_holandes/core/utils/api_date.dart';

class FakeTeacherData {
  const FakeTeacherData._();

  static const latency = Duration(milliseconds: 600);
  static const teacherName = 'Carla Mendoza';
  static const teacherEmail = 'cmendoza@boliviano-holandes.edu.bo';
  static const maxReasonLength = 200;
  static const codeBase = 100;

  static const _students = [
    ('Aguilar', 'Rodrigo'),
    ('Castro', 'Valeria'),
    ('Flores', 'Mateo'),
    ('Gutiérrez', 'Diego'),
    ('Mamani', 'Camila'),
    ('Rojas', 'Sofía'),
    ('Suárez', 'Andrés'),
    ('Vargas', 'Lucía'),
  ];

  static const licenseStudentIndex = 4;

  static const _slots = [
    (id: 1, start: '08:00', end: '08:45', parallel: '3.º Secundaria B', subject: 'Matemática', takenAt: '08:03'),
    (id: 2, start: '09:00', end: '09:45', parallel: '2.º Secundaria A', subject: 'Matemática', takenAt: '09:52'),
    (id: 3, start: '10:30', end: '11:15', parallel: '1.º Secundaria A', subject: 'Matemática', takenAt: null),
    (id: 4, start: '11:30', end: '12:15', parallel: '1.º Secundaria A', subject: 'Física', takenAt: null),
  ];

  static const assignments = [
    {'paraleloId': 1, 'paralelo': '3.º Secundaria B', 'materiaId': 10, 'materia': 'Matemática'},
    {'paraleloId': 2, 'paralelo': '2.º Secundaria A', 'materiaId': 10, 'materia': 'Matemática'},
    {'paraleloId': 3, 'paralelo': '1.º Secundaria A', 'materiaId': 10, 'materia': 'Matemática'},
    {'paraleloId': 3, 'paralelo': '1.º Secundaria A', 'materiaId': 11, 'materia': 'Física'},
  ];

  static List<int> initiallyTakenIds() {
    return [
      for (final slot in _slots)
        if (slot.takenAt != null) slot.id,
    ];
  }

  static String listId(int scheduleId) => 'fake-list-$scheduleId';

  static Map<String, dynamic> classEntry(int scheduleId, bool isTaken) {
    final slot = _slots.firstWhere((item) => item.id == scheduleId);
    return {
      'horarioClaseId': slot.id,
      'bloque': {'horaInicio': slot.start, 'horaFin': slot.end},
      'paralelo': slot.parallel,
      'materia': slot.subject,
      'estado': isTaken ? 'TOMADA' : 'PENDIENTE',
      'listaId': isTaken ? listId(slot.id) : null,
    };
  }

  static List<int> scheduleIds() => [for (final slot in _slots) slot.id];

  static Map<String, dynamic> preload(int scheduleId) {
    return {
      'alumnos': [
        for (var index = 0; index < _students.length; index++)
          {
            'codigo': studentCode(scheduleId, index),
            'nombreCompleto': '${_students[index].$1} ${_students[index].$2}',
            'marca': index == licenseStudentIndex ? 'L' : 'P',
            'licenciaId': index == licenseStudentIndex ? 'fake-license' : null,
          },
      ],
    };
  }

  static int studentCode(int scheduleId, int index) {
    return scheduleId * codeBase + index + 1;
  }

  static Map<String, dynamic> takenList({
    required int scheduleId,
    required DateTime registeredAt,
    required Map<int, String> marks,
  }) {
    final slot = _slots.firstWhere((item) => item.id == scheduleId);
    final id = listId(scheduleId);
    return {
      'id': id,
      'fecha': ApiDate.format(registeredAt),
      'paralelo': slot.parallel,
      'materia': slot.subject,
      'registradaEn': registeredAt.toUtc().toIso8601String(),
      'registros': [
        for (var index = 0; index < _students.length; index++)
          {
            'id': recordId(scheduleId, index),
            'alumno': {
              'codigo': studentCode(scheduleId, index),
              'nombres': _students[index].$2,
              'apellidos': _students[index].$1,
            },
            'marca': marks[studentCode(scheduleId, index)] ?? 'P',
          },
      ],
    };
  }

  static String recordId(int scheduleId, int index) {
    return 'fake-record-$scheduleId-${index + 1}';
  }

  static Map<int, String> initialMarks(int scheduleId) {
    return {
      studentCode(scheduleId, 3): 'F',
      studentCode(scheduleId, 6): 'A',
    };
  }

  static DateTime initialRegisteredAt(int scheduleId, DateTime today) {
    final slot = _slots.firstWhere((item) => item.id == scheduleId);
    final parts = slot.takenAt!.split(':');
    return DateTime(
      today.year,
      today.month,
      today.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }
}
