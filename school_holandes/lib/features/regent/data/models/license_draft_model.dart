import 'package:school_holandes/core/utils/api_date.dart';
import 'package:school_holandes/features/regent/domain/entities/license_draft.dart';

class LicenseDraftModel {
  const LicenseDraftModel._();

  static Map<String, dynamic> toJson(LicenseDraft draft) {
    return {
      _studentKey: draft.studentCode,
      _fromKey: ApiDate.format(draft.from),
      _toKey: ApiDate.format(draft.to),
      _reasonKey: draft.reason,
      _mediumKey: draft.medium.code,
    };
  }

  static const _studentKey = 'alumnoId';
  static const _fromKey = 'fechaDesde';
  static const _toKey = 'fechaHasta';
  static const _reasonKey = 'motivo';
  static const _mediumKey = 'medioRecepcion';
}
