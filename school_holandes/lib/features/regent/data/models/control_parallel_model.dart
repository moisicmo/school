import 'package:school_holandes/features/regent/domain/entities/control_parallel.dart';

class ControlParallelModel extends ControlParallel {
  const ControlParallelModel({
    required super.id,
    required super.name,
    required super.isTaken,
    required super.absenteeCount,
  });

  factory ControlParallelModel.fromJson(Map<String, dynamic> json) {
    final absentees = json[_absenteesKey] as List<dynamic>? ?? const [];

    return ControlParallelModel(
      id: json[_idKey] as String,
      name: json[_nameKey] as String,
      isTaken: json[_stateKey] == _takenState,
      absenteeCount: absentees.length,
    );
  }

  static const _idKey = 'paraleloId';
  static const _nameKey = 'nombre';
  static const _stateKey = 'estado';
  static const _absenteesKey = 'faltantes';
  static const _takenState = 'TOMADA';
}
