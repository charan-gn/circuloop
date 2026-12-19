import 'dart:typed_data';

const String _hexDigits = '0123456789abcdef';

/// Lowercase hex encoding.
String hexEncode(List<int> bytes) {
  final buffer = StringBuffer();
  for (final byte in bytes) {
    buffer.write(_hexDigits[(byte >> 4) & 0xF]);
    buffer.write(_hexDigits[byte & 0xF]);
  }
  return buffer.toString();
}

/// Decodes an even-length hex string (case-insensitive).
Uint8List hexDecode(String hex) {
  final text = hex.trim();
  if (text.length.isOdd) {
    throw const FormatException('hex string must have even length');
  }
  final out = Uint8List(text.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    final hi = _nibble(text.codeUnitAt(i * 2));
    final lo = _nibble(text.codeUnitAt(i * 2 + 1));
    out[i] = (hi << 4) | lo;
  }
  return out;
}

int _nibble(int codeUnit) {
  if (codeUnit >= 0x30 && codeUnit <= 0x39) return codeUnit - 0x30;
  if (codeUnit >= 0x61 && codeUnit <= 0x66) return codeUnit - 0x61 + 10;
  if (codeUnit >= 0x41 && codeUnit <= 0x46) return codeUnit - 0x41 + 10;
  throw FormatException('invalid hex character: ${String.fromCharCode(codeUnit)}');
}

/// Constant-time-ish byte comparison helper.
bool bytesEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}
