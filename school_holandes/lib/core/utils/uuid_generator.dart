import 'dart:math';

class UuidGenerator {
  const UuidGenerator._();

  static const _byteCount = 16;
  static const _byteRange = 256;
  static const _versionIndex = 6;
  static const _variantIndex = 8;
  static const _versionMask = 0x0f;
  static const _versionBits = 0x40;
  static const _variantMask = 0x3f;
  static const _variantBits = 0x80;
  static const _hexRadix = 16;
  static const _hexWidth = 2;
  static const _separatorOffsets = {4, 6, 8, 10};
  static const _separator = '-';

  static final _random = Random.secure();

  static String v4() {
    final bytes = List<int>.generate(_byteCount, (_) => _random.nextInt(_byteRange));
    bytes[_versionIndex] = (bytes[_versionIndex] & _versionMask) | _versionBits;
    bytes[_variantIndex] = (bytes[_variantIndex] & _variantMask) | _variantBits;

    final buffer = StringBuffer();
    for (var index = 0; index < bytes.length; index++) {
      if (_separatorOffsets.contains(index)) buffer.write(_separator);
      buffer.write(bytes[index].toRadixString(_hexRadix).padLeft(_hexWidth, '0'));
    }
    return buffer.toString();
  }
}
