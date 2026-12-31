import 'package:school_holandes/core/constants/app_strings.dart';

class Validators {
  const Validators._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static final _phone = RegExp(r'^\+?\d{7,19}$');

  static String? phone(String? value) {
    final missing = required(value);
    if (missing != null) return missing;
    if (!_phone.hasMatch(value!.trim())) return AppStrings.invalidPhone;
    return null;
  }

  static String? email(String? value) {
    final missing = required(value);
    if (missing != null) return missing;
    if (!_email.hasMatch(value!.trim())) return AppStrings.invalidEmail;
    return null;
  }

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.requiredField;
    }
    return null;
  }
}
