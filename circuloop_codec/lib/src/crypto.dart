import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:pointycastle/export.dart' as pc;

import 'bytes.dart';
import 'constants.dart';

/// P-256 helpers: deterministic RFC-6979 signing, raw r||s signatures and
/// conversion from Android Keystore DER signatures.
class P256Crypto {
  P256Crypto._();

  static final pc.ECCurve_secp256r1 _curve = pc.ECCurve_secp256r1();

  static pc.ECDomainParameters get domain => _curve;

  /// Generates a private key (32-byte hex) and its uncompressed public key
  /// (65-byte hex, `04 || X || Y`).
  static ({String privateKeyHex, String publicKeyHex}) generateKeyPair({
    Uint8List? seed,
  }) {
    BigInt d;
    if (seed != null) {
      if (seed.length < 32) {
        throw CodecException('bad_seed', 'seed must be at least 32 bytes');
      }
      d = _bytesToBigInt(seed.sublist(seed.length - 32));
      if (d == BigInt.zero) d = BigInt.one;
    } else {
      final random = math.Random.secure();
      final randomBytes = Uint8List.fromList(
        List<int>.generate(32, (_) => random.nextInt(256)),
      );
      d = _bytesToBigInt(randomBytes);
      if (d == BigInt.zero) d = BigInt.one;
    }
    d = d % (_curve.n - BigInt.one) + BigInt.one;
    final publicPoint = (_curve.G * d)!;
    final publicBytes = publicPoint.getEncoded(false);
    return (
      privateKeyHex: _bigIntToFixedHex(d, 32),
      publicKeyHex: WireBytes.toHex(publicBytes),
    );
  }

  /// Derives the uncompressed 65-byte public key for a 32-byte private key.
  static String publicKeyFromPrivate(String privateKeyHex) {
    final normalized = WireBytes.normalizePrivateKey(privateKeyHex);
    final d = BigInt.parse(normalized, radix: 16);
    if (d <= BigInt.zero || d >= _curve.n) {
      throw CodecException('bad_private_key', 'private key out of range');
    }
    final point = (_curve.G * d)!;
    return WireBytes.toHex(point.getEncoded(false));
  }

  /// Actor id = first 8 bytes of SHA-256 of the uncompressed public key.
  static String actorIdFromPublicKey(String publicKeyHex) {
    final normalized = WireBytes.normalizePublicKey(publicKeyHex);
    final digest = crypto.sha256.convert(WireBytes.fromHex(normalized)).bytes;
    return WireBytes.toHex(digest.sublist(0, actorIdBytes));
  }

  /// Returns true for a well-formed, on-curve uncompressed P-256 key.
  static bool isValidPublicKey(String publicKeyHex) {
    try {
      final normalized = WireBytes.normalizePublicKey(publicKeyHex);
      final point = _curve.curve.decodePoint(WireBytes.fromHex(normalized));
      if (point == null || point.isInfinity) return false;
      final curve = _curve.curve;
      final x = point.x!;
      final y = point.y!;
      final left = y.square();
      final right = x.square() * x + curve.a! * x + curve.b!;
      return left.toBigInteger() == right.toBigInteger();
    } catch (_) {
      return false;
    }
  }

  /// Signs [body] with deterministic RFC-6979 ECDSA/P-256/SHA-256 and returns
  /// the raw 64-byte `r || s` signature (normalized to low-s).
  static Uint8List signBody(Uint8List body, String privateKeyHex) {
    final normalized = WireBytes.normalizePrivateKey(privateKeyHex);
    final d = BigInt.parse(normalized, radix: 16);
    if (d <= BigInt.zero || d >= _curve.n) {
      throw CodecException('bad_private_key', 'private key out of range');
    }
    final signer = pc.ECDSASigner(
      pc.SHA256Digest(),
      pc.HMac.withDigest(pc.SHA256Digest()),
    );
    signer.init(
      true,
      pc.PrivateKeyParameter<pc.ECPrivateKey>(pc.ECPrivateKey(d, _curve)),
    );
    final signature = signer.generateSignature(body) as pc.ECSignature;
    var s = signature.s;
    if (s > (_curve.n >> 1)) {
      s = _curve.n - s;
    }
    return _rawSignature(signature.r, s);
  }

  /// Verifies a raw 64-byte `r || s` signature. DER signatures, wrong lengths
  /// and malformed public keys are rejected without throwing.
  static bool verifyBody({
    required Uint8List body,
    required List<int> signature,
    required String publicKeyHex,
  }) {
    if (signature.length != signatureBytes) return false;
    if (_looksLikeDerSignature(signature)) return false;
    final r = _bytesToBigInt(signature.sublist(0, 32));
    final s = _bytesToBigInt(signature.sublist(32, 64));
    if (r <= BigInt.zero || r >= _curve.n) return false;
    if (s <= BigInt.zero || s >= _curve.n) return false;
    try {
      final normalizedKey = WireBytes.normalizePublicKey(publicKeyHex);
      final encodedKey = WireBytes.fromHex(normalizedKey);
      final point = _curve.curve.decodePoint(encodedKey);
      if (point == null || point.isInfinity) return false;
      // Reject points that are not on the P-256 curve: y^2 == x^3 + ax + b.
      final curve = _curve.curve;
      final x = point.x!;
      final y = point.y!;
      final left = y.square();
      final right = x.square() * x + curve.a! * x + curve.b!;
      if (left.toBigInteger() != right.toBigInteger()) return false;
      final verifier = pc.ECDSASigner(pc.SHA256Digest());
      verifier.init(
        false,
        pc.PublicKeyParameter<pc.ECPublicKey>(pc.ECPublicKey(point, _curve)),
      );
      return verifier.verifySignature(body, pc.ECSignature(r, s));
    } catch (_) {
      return false;
    }
  }

  /// Converts an Android Keystore DER-encoded ECDSA signature into the raw
  /// 64-byte `r || s` form accepted on the wire.
  static Uint8List derDecodeToRaw(List<int> der) {
    final bytes = der is Uint8List ? der : Uint8List.fromList(der);
    var offset = 0;

    if (bytes.isEmpty || bytes[offset++] != 0x30) {
      throw CodecException('bad_der', 'DER signature must start with 0x30');
    }

    final sequenceLength = _readDerLength(bytes, offset, 'sequence');
    offset = sequenceLength.nextOffset;
    final sequenceEnd = offset + sequenceLength.length;
    if (sequenceEnd != bytes.length) {
      throw CodecException(
        'bad_der',
        'DER signature has trailing or missing bytes',
      );
    }

    final r = _readDerInteger(bytes, offset, sequenceEnd);
    offset = r.nextOffset;
    final s = _readDerInteger(bytes, offset, sequenceEnd);
    offset = s.nextOffset;
    if (offset != sequenceEnd) {
      throw CodecException('bad_der', 'DER signature has extra elements');
    }
    return _rawSignature(r.value, s.value);
  }

  /// Converts a raw 64-byte `r || s` signature to minimal DER (useful in
  /// tests and bridge tooling).
  static Uint8List rawToDer(List<int> raw) {
    if (raw.length != signatureBytes) {
      throw CodecException(
        'bad_signature_length',
        'raw signature must be exactly $signatureBytes bytes',
      );
    }
    final r = _trimInteger(_bytesToBigInt(raw.sublist(0, 32)));
    final s = _trimInteger(_bytesToBigInt(raw.sublist(32, 64)));
    final rPart = <int>[0x02, ..._encodeLength(r.length), ...r];
    final sPart = <int>[0x02, ..._encodeLength(s.length), ...s];
    final bodyLength = rPart.length + sPart.length;
    return Uint8List.fromList(<int>[
      0x30,
      ..._encodeLength(bodyLength),
      ...rPart,
      ...sPart,
    ]);
  }

  /// Returns true when [signature] is a valid DER-encoded ECDSA signature.
  /// Used to reject DER signatures on the raw wire.
  static bool isDerSignature(List<int> signature) =>
      _looksLikeDerSignature(signature);

  static bool _looksLikeDerSignature(List<int> signature) {
    if (signature.length < 8 || signature[0] != 0x30) return false;
    try {
      final raw = derDecodeToRaw(signature);
      return raw.length == signatureBytes;
    } on CodecException {
      return false;
    }
  }

  static ({int length, int nextOffset}) _readDerLength(
    Uint8List bytes,
    int offset,
    String what,
  ) {
    if (offset >= bytes.length) {
      throw CodecException('bad_der', 'DER $what length is missing');
    }
    final first = bytes[offset++];
    if ((first & 0x80) == 0) {
      return (length: first, nextOffset: offset);
    }
    final count = first & 0x7f;
    if (count == 0 || count > 4) {
      throw CodecException('bad_der', 'DER $what uses unsupported length');
    }
    if (offset + count > bytes.length) {
      throw CodecException('bad_der', 'DER $what length is truncated');
    }
    var length = 0;
    for (var i = 0; i < count; i++) {
      length = (length << 8) | bytes[offset++];
    }
    if (length < 0x80) {
      throw CodecException('bad_der', 'DER $what length is not minimal');
    }
    return (length: length, nextOffset: offset);
  }

  static ({BigInt value, int nextOffset}) _readDerInteger(
    Uint8List bytes,
    int offset,
    int limit,
  ) {
    if (offset >= limit || bytes[offset] != 0x02) {
      throw CodecException('bad_der', 'DER integer tag missing');
    }
    offset++;
    final lengthInfo = _readDerLength(bytes, offset, 'integer');
    offset = lengthInfo.nextOffset;
    final end = offset + lengthInfo.length;
    if (lengthInfo.length == 0 || end > limit) {
      throw CodecException('bad_der', 'DER integer length invalid');
    }
    final value = bytes.sublist(offset, end);
    if (value[0] & 0x80 != 0) {
      throw CodecException('bad_der', 'DER integer must be positive');
    }
    if (value.length > 1 && value[0] == 0 && (value[1] & 0x80) == 0) {
      throw CodecException('bad_der', 'DER integer is not minimally encoded');
    }
    var valueBytes = value;
    if (valueBytes.length > 1 && valueBytes[0] == 0) {
      valueBytes = Uint8List.fromList(valueBytes.sublist(1));
    }
    if (valueBytes.length > 32) {
      throw CodecException('bad_der', 'DER integer exceeds P-256 size');
    }
    return (value: _bytesToBigInt(valueBytes), nextOffset: end);
  }

  static List<int> _trimInteger(BigInt value) {
    if (value <= BigInt.zero) {
      return const <int>[0];
    }
    var bytes = <int>[];
    var current = value;
    while (current > BigInt.zero) {
      bytes.insert(0, (current & BigInt.from(0xff)).toInt());
      current = current >> 8;
    }
    if (bytes.isNotEmpty && bytes[0] & 0x80 != 0) {
      bytes.insert(0, 0x00);
    }
    return bytes;
  }

  static List<int> _encodeLength(int length) {
    if (length < 0x80) return <int>[length];
    final bytes = <int>[];
    var current = length;
    while (current > 0) {
      bytes.insert(0, current & 0xff);
      current >>= 8;
    }
    return <int>[0x80 | bytes.length, ...bytes];
  }

  static Uint8List _rawSignature(BigInt r, BigInt s) {
    final out = Uint8List(signatureBytes);
    final rBytes = _bigIntToBytes(r, 32);
    final sBytes = _bigIntToBytes(s, 32);
    out.setRange(0, 32, rBytes);
    out.setRange(32, 64, sBytes);
    return out;
  }

  static Uint8List _bigIntToBytes(BigInt value, int length) {
    final out = Uint8List(length);
    var current = value;
    for (var i = length - 1; i >= 0; i--) {
      out[i] = (current & BigInt.from(0xff)).toInt();
      current = current >> 8;
    }
    if (current != BigInt.zero) {
      throw CodecException('bad_int', 'integer does not fit in $length bytes');
    }
    return out;
  }

  static String _bigIntToFixedHex(BigInt value, int length) =>
      WireBytes.toHex(_bigIntToBytes(value, length));

  static BigInt _bytesToBigInt(List<int> bytes) {
    var value = BigInt.zero;
    for (final byte in bytes) {
      value = (value << 8) | BigInt.from(byte);
    }
    return value;
  }
}
