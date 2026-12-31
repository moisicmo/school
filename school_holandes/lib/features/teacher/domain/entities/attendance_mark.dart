enum AttendanceMark {
  present('P'),
  absent('F'),
  late('A'),
  license('L');

  const AttendanceMark(this.code);

  final String code;

  static AttendanceMark fromCode(String code) {
    return AttendanceMark.values.firstWhere((mark) => mark.code == code);
  }
}
