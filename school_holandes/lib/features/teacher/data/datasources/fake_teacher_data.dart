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
    (id: '00000000-0000-4000-8000-000000000001', start: '08:00', end: '08:45', parallel: '3.º Secundaria B', subject: 'Matemática', takenAt: '08:03'),
    (id: '00000000-0000-4000-8000-000000000002', start: '09:00', end: '09:45', parallel: '2.º Secundaria A', subject: 'Matemática', takenAt: '09:52'),
    (id: '00000000-0000-4000-8000-000000000003', start: '10:30', end: '11:15', parallel: '1.º Secundaria A', subject: 'Matemática', takenAt: null),
    (id: '00000000-0000-4000-8000-000000000004', start: '11:30', end: '12:15', parallel: '1.º Secundaria A', subject: 'Física', takenAt: null),
  ];

  static const _parallel3B = '00000000-0000-4000-8000-0000000000a1';
  static const _parallel2A = '00000000-0000-4000-8000-0000000000a2';
  static const _parallel1A = '00000000-0000-4000-8000-0000000000a3';
  static const _math = '00000000-0000-4000-8000-0000000000b1';
  static const _physics = '00000000-0000-4000-8000-0000000000b2';

  static const assignments = [
    {'paraleloId': _parallel3B, 'paralelo': '3.º Secundaria B', 'materiaId': _math, 'materia': 'Matemática'},
    {'paraleloId': _parallel2A, 'paralelo': '2.º Secundaria A', 'materiaId': _math, 'materia': 'Matemática'},
    {'paraleloId': _parallel1A, 'paralelo': '1.º Secundaria A', 'materiaId': _math, 'materia': 'Matemática'},
    {'paraleloId': _parallel1A, 'paralelo': '1.º Secundaria A', 'materiaId': _physics, 'materia': 'Física'},
  ];

  static List<String> initiallyTakenIds() {
    return [
      for (final slot in _slots)
        if (slot.takenAt != null) slot.id,
    ];
  }

  static String listId(String scheduleId) => 'fake-list-$scheduleId';

  static Map<String, dynamic> classEntry(String scheduleId, bool isTaken) {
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

  static List<String> scheduleIds() => [for (final slot in _slots) slot.id];

  static Map<String, dynamic> preload(String scheduleId) {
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

  static int studentCode(String scheduleId, int index) {
    return _number(scheduleId) * codeBase + index + 1;
  }

  static int _number(String scheduleId) {
    return _slots.indexWhere((slot) => slot.id == scheduleId) + 1;
  }

  static Map<String, dynamic> takenList({
    required String scheduleId,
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

  static String recordId(String scheduleId, int index) {
    return 'fake-record-${_number(scheduleId)}-${index + 1}';
  }

  static Map<int, String> initialMarks(String scheduleId) {
    return {
      studentCode(scheduleId, 3): 'F',
      studentCode(scheduleId, 6): 'A',
    };
  }

  static DateTime initialRegisteredAt(String scheduleId, DateTime today) {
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
