import 'dart:convert';
import 'dart:typed_data';

import 'constants.dart';

/// Hex helpers and fixed-width, big-endian integer writers.
class WireBytes {
  WireBytes._();

  static String toHex(List<int> bytes) {
    final buffer = StringBuffer();
    for (final byte in bytes) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  static Uint8List fromHex(String value, {String? code}) {
    final normalized = value.trim().toLowerCase();
    if (normalized.length.isOdd) {
      throw CodecException(code ?? 'bad_hex', 'hex string has odd length');
    }
    final out = Uint8List(normalized.length ~/ 2);
    for (var i = 0; i < out.length; i++) {
      final pair = normalized.substring(i * 2, i * 2 + 2);
      final parsed = int.tryParse(pair, radix: 16);
      if (parsed == null) {
        throw CodecException(code ?? 'bad_hex', 'invalid hex byte "$pair"');
      }
      out[i] = parsed;
    }
    return out;
  }

  static String normalizeFixedHex(
    String value, {
    required int bytes,
    required String name,
  }) {
    final normalized = value.trim().toLowerCase();
    if (normalized.length != bytes * 2) {
      throw CodecException(
        'bad_$name',
        '$name must be ${bytes * 2} hex characters (${bytes ~/ 2} bytes)',
      );
    }
    try {
      fromHex(normalized, code: 'bad_$name');
    } on CodecException {
      throw CodecException('bad_$name', '$name must contain hex characters');
    }
    return normalized;
  }

  static String id8(String value, String name) =>
      normalizeFixedHex(value, bytes: actorIdBytes, name: name);

  static String id12(String value, String name) =>
      normalizeFixedHex(value, bytes: entityIdBytes, name: name);

  static String normalizePublicKey(String value) {
    final normalized = normalizeFixedHex(value, bytes: 65, name: 'public_key');
    if (!normalized.startsWith('04')) {
      throw CodecException(
        'bad_public_key',
        'public key must be the 65-byte uncompressed P-256 point',
      );
    }
    return normalized;
  }

  static String normalizePrivateKey(String value) =>
      normalizeFixedHex(value, bytes: 32, name: 'private_key');

  static Uint8List utf8Bytes(String value) =>
      Uint8List.fromList(utf8.encode(value));
}

/// Growable big-endian byte writer used by the wire encoders.
class WireWriter {
  final BytesBuilder _builder = BytesBuilder(copy: false);

  void u8(int value) {
    if (value < 0 || value > 0xff) {
      throw RangeError.range(value, 0, 0xff, 'u8');
    }
    _builder.addByte(value);
  }

  void u16(int value) {
    if (value < 0 || value > 0xffff) {
      throw RangeError.range(value, 0, 0xffff, 'u16');
    }
    _builder.addByte((value >> 8) & 0xff);
    _builder.addByte(value & 0xff);
  }

  void u32(int value) {
    if (value < 0 || value > 0xffffffff) {
      throw RangeError.range(value, 0, 0xffffffff, 'u32');
    }
    _builder.addByte((value >> 24) & 0xff);
    _builder.addByte((value >> 16) & 0xff);
    _builder.addByte((value >> 8) & 0xff);
    _builder.addByte(value & 0xff);
  }

  /// 64-bit big-endian integer. Dart ints are signed 64-bit; we only use
  /// non-negative values up to 2^63-1 for epoch timestamps and counters.
  void u64(int value) {
    if (value < 0) {
      throw RangeError.range(value, 0, 0x7fffffffffffffff, 'u64');
    }
    final high = value ~/ 0x100000000;
    final low = value % 0x100000000;
    u32(high);
    u32(low);
  }

  void bytes(List<int> value) => _builder.add(value);

  void fixedHex(String value, int byteLength, String name) {
    final normalized = WireBytes.normalizeFixedHex(
      value,
      bytes: byteLength,
      name: name,
    );
    bytes(WireBytes.fromHex(normalized, code: 'bad_$name'));
  }

  Uint8List takeBytes() => _builder.toBytes();
}

/// Bounds-checked big-endian byte reader.
class WireReader {
  WireReader(this.bytes, {this.context = 'message'});

  final Uint8List bytes;
  final String context;
  int _offset = 0;

  int get remaining => bytes.length - _offset;

  void expectEnd() {
    if (remaining != 0) {
      throw CodecException(
        'bad_length',
        '$context has $remaining unexpected trailing byte(s)',
      );
    }
  }

  void _need(int count, String field) {
    if (remaining < count) {
      throw CodecException(
        'bad_length',
        '$context is truncated while reading $field',
      );
    }
  }

  int u8(String field) {
    _need(1, field);
    return bytes[_offset++];
  }

  int u16(String field) {
    _need(2, field);
    final value = (bytes[_offset] << 8) | bytes[_offset + 1];
    _offset += 2;
    return value;
  }

  int u32(String field) {
    _need(4, field);
    final value =
        (bytes[_offset] << 24) |
        (bytes[_offset + 1] << 16) |
        (bytes[_offset + 2] << 8) |
        bytes[_offset + 3];
    _offset += 4;
    return value;
  }

  int u64(String field) {
    _need(8, field);
    final high = u32('$field.high');
    final low = u32('$field.low');
    if (high >= 0x80000000) {
      throw CodecException('bad_int', '$field exceeds signed 64-bit range');
    }
    return high * 0x100000000 + low;
  }

  Uint8List raw(int count, String field) {
    _need(count, field);
    final out = Uint8List.sublistView(bytes, _offset, _offset + count);
    _offset += count;
    return Uint8List.fromList(out);
  }

  String fixedHex(int byteLength, String field) =>
      WireBytes.toHex(raw(byteLength, field));
}
