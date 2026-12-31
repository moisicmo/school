import 'package:school_holandes/core/utils/api_date.dart';

class FakeParentData {
  const FakeParentData._();

  static const latency = Duration(milliseconds: 400);

  static const sofiaCode = 20210457;
  static const diegoCode = 20210458;

  static const guardianFullName = 'Roberto Gutiérrez';
  static const unreadCommunications = 1;

  static const profile = <String, dynamic>{
    'id': 'fake-user-id',
    'nombreCompleto': guardianFullName,
    'nombreUsuario': 'rgutierrez',
    'correo': 'roberto.gutierrez@correo.com',
    'roles': ['PADRE'],
    'celular': '71234567',
  };

  static const children = <Map<String, dynamic>>[
    {
      'codigo': sofiaCode,
      'nombres': 'Sofía',
      'apellidos': 'Gutiérrez Mamani',
      'paralelo': '5.º Primaria A',
      'avisosNoLeidos': 1,
    },
    {
      'codigo': diegoCode,
      'nombres': 'Diego',
      'apellidos': 'Gutiérrez Mamani',
      'paralelo': '1.º Secundaria A',
      'avisosNoLeidos': 1,
    },
  ];

  static Map<String, dynamic>? studentDay(int studentCode, DateTime date) {
    final classes = _classesByStudent[studentCode];
    final summary = _summaryByStudent[studentCode];
    if (classes == null || summary == null) return null;

    return {
      'fecha': ApiDate.format(date),
      'clases': classes,
      'resumenMes': summary,
    };
  }

  static const _classesByStudent = {
    sofiaCode: [
      {'hora': '08:00', 'materia': 'Lenguaje', 'marca': 'P'},
      {'hora': '08:45', 'materia': 'Matemática', 'marca': 'P'},
      {'hora': '09:45', 'materia': 'Sociales', 'marca': 'A'},
    ],
    diegoCode: [
      {'hora': '08:00', 'materia': 'Lenguaje', 'marca': 'P'},
      {'hora': '08:45', 'materia': 'Ciencias', 'marca': 'P'},
      {'hora': '09:45', 'materia': 'Matemática', 'marca': 'F'},
      {'hora': '10:30', 'materia': 'Matemática', 'marca': 'F'},
    ],
  };

  static const _summaryByStudent = {
    sofiaCode: {'faltas': 0, 'atrasos': 2, 'tareasPendientes': 1},
    diegoCode: {'faltas': 3, 'atrasos': 1, 'tareasPendientes': 2},
  };
}
