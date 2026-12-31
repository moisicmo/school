import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';

class ClassSlotModel extends ClassSlot {
  const ClassSlotModel({
    required super.scheduleId,
    required super.startTime,
    required super.endTime,
    required super.parallel,
    required super.subject,
    required super.date,
    super.listId,
  });

  factory ClassSlotModel.fromJson(Map<String, dynamic> json, DateTime date) {
    final block = json[_blockKey] as Map<String, dynamic>;
    final isTaken = json[_stateKey] == _takenState;

    return ClassSlotModel(
      scheduleId: json[_scheduleIdKey] as String,
      startTime: block[_startKey] as String,
      endTime: block[_endKey] as String,
      parallel: json[_parallelKey] as String,
      subject: json[_subjectKey] as String,
      date: date,
      listId: isTaken ? json[_listIdKey] as String? : null,
    );
  }

  static const _scheduleIdKey = 'horarioClaseId';
  static const _blockKey = 'bloque';
  static const _startKey = 'horaInicio';
  static const _endKey = 'horaFin';
  static const _parallelKey = 'paralelo';
  static const _subjectKey = 'materia';
  static const _stateKey = 'estado';
  static const _listIdKey = 'listaId';
  static const _takenState = 'TOMADA';
}
