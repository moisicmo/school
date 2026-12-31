import 'package:school_holandes/features/interviews/domain/entities/reschedule_request.dart';

class RescheduleRequestModel {
  const RescheduleRequestModel(this._request);

  final RescheduleRequest _request;

  static const _padding = 2;

  Map<String, dynamic> toJson() {
    final at = _request.suggestedAt;
    return {
      'fechaSugerida': '${at.year}-${_pad(at.month)}-${_pad(at.day)}',
      'horaSugerida': '${_pad(at.hour)}:${_pad(at.minute)}',
      'nota': _request.note,
    };
  }

  static String _pad(int value) => value.toString().padLeft(_padding, '0');
}
