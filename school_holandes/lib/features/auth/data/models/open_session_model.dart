import 'package:school_holandes/features/auth/domain/entities/open_session.dart';

class OpenSessionModel extends OpenSession {
  const OpenSessionModel({
    required super.id,
    required super.description,
    required super.lastUsedAt,
  });

  factory OpenSessionModel.fromJson(Map<String, dynamic> json) {
    return OpenSessionModel(
      id: json[_idKey] as String,
      description: json[_descriptionKey] as String,
      lastUsedAt: DateTime.parse(json[_lastUsedKey] as String).toLocal(),
    );
  }

  static const _idKey = 'id';
  static const _descriptionKey = 'descripcion';
  static const _lastUsedKey = 'ultimoUsoEn';
}
