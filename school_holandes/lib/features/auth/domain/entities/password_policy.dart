class PasswordPolicy {
  const PasswordPolicy._();

  static const minLength = 6;

  static final _digit = RegExp(r'\d');

  static bool hasMinLength(String value) => value.length >= minLength;

  static bool hasDigit(String value) => _digit.hasMatch(value);

  static bool isValid(String value) => hasMinLength(value) && hasDigit(value);
}
