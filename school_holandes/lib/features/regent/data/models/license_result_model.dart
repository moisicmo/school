import 'package:school_holandes/features/regent/domain/entities/license_result.dart';

class LicenseResultModel extends LicenseResult {
  const LicenseResultModel({
    required super.id,
    required super.convertibleRecordIds,
  });

  factory LicenseResultModel.fromJson(Map<String, dynamic> json) {
    final convertible = json[_convertibleKey] as List<dynamic>? ?? const [];

    return LicenseResultModel(
      id: json[_idKey] as String,
      convertibleRecordIds: [
        for (final item in convertible.cast<Map<String, dynamic>>())
          item[_recordIdKey] as String,
      ],
    );
  }

  static const _idKey = 'id';
  static const _convertibleKey = 'faltasConvertibles';
  static const _recordIdKey = 'registroId';
}
