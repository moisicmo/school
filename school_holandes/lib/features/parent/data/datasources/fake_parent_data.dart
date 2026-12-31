import 'package:school_holandes/features/parent/domain/entities/attendance_status.dart';
import 'package:school_holandes/features/parent/domain/entities/class_session.dart';
import 'package:school_holandes/features/parent/domain/entities/monthly_summary.dart';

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

  static const classesByStudent = {
    sofiaCode: [
      ClassSession(
        time: '08:00',
        subject: 'Lenguaje',
        status: AttendanceStatus.present,
      ),
      ClassSession(
        time: '08:45',
        subject: 'Matemática',
        status: AttendanceStatus.present,
      ),
      ClassSession(
        time: '09:45',
        subject: 'Sociales',
        status: AttendanceStatus.late,
      ),
    ],
    diegoCode: [
      ClassSession(
        time: '08:00',
        subject: 'Lenguaje',
        status: AttendanceStatus.present,
      ),
      ClassSession(
        time: '08:45',
        subject: 'Ciencias',
        status: AttendanceStatus.present,
      ),
      ClassSession(
        time: '09:45',
        subject: 'Matemática',
        status: AttendanceStatus.absent,
      ),
      ClassSession(
        time: '10:30',
        subject: 'Matemática',
        status: AttendanceStatus.absent,
      ),
    ],
  };

  static const summaryByStudent = {
    sofiaCode: MonthlySummary(absences: 0, delays: 2, pendingTasks: 1),
    diegoCode: MonthlySummary(absences: 3, delays: 1, pendingTasks: 2),
  };
}
