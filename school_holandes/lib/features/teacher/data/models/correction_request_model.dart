import 'package:school_holandes/features/teacher/domain/entities/correction_request.dart';

class CorrectionRequestModel {
  const CorrectionRequestModel._();

  static Map<String, dynamic> toJson(CorrectionRequest request) {
    return {
      _newMarkKey: request.newMark.code,
      _reasonKey: request.reason,
      if (request.licenseMedium != null)
        _mediumKey: request.licenseMedium!.code,
    };
  }

  static const _newMarkKey = 'marcaNueva';
  static const _reasonKey = 'motivo';
  static const _mediumKey = 'medioLicencia';
}
