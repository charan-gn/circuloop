import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:pointycastle/export.dart' as pc;

import 'constants.dart';

/// Thrown when a frame, body, key or signature is malformed.
class CodecException implements Exception {
  final String message;
  const CodecException(this.message);

  @override
  String toString() => 'CodecException: $message';
}

final pc.ECDomainParameters _p256 = pc.ECDomainParameters('prime256v1');

/// SHA-256 digest.
Uint8List sha256(List<int> data) =>
    Uint8List.fromList(crypto.sha256.convert(data).bytes);

BigInt _bytesToBigInt(List<int> bytes) {
  var result = BigInt.zero;
  for (final b in bytes) {
    result = (result << 8) | BigInt.from(b & 0xFF);
  }
  return result;
}

Uint8List _bigIntToFixed(BigInt value, int length) {
  if (value.isNegative) throw const CodecException('negative integer');
  final out = Uint8List(length);
  var v = value;
  for (var i = length - 1; i >= 0; i--) {
    out[i] = (v & BigInt.from(0xFF)).toInt();
    v = v >> 8;
  }
  if (v != BigInt.zero) {
    throw CodecException('integer does not fit in $length bytes');
  }
  return out;
}

/// Derives the compressed (33-byte, `02/03 || X`) P-256 public key from a
/// 32-byte big-endian private scalar.
Uint8List publicKeyFromPrivateKey(List<int> privateKey32) {
  if (privateKey32.length != 32) {
    throw const CodecException('private key must be 32 bytes');
  }
  final d = _bytesToBigInt(privateKey32);
  if (d <= BigInt.zero || d >= _p256.n) {
    throw const CodecException('private key scalar out of range');
  }
  final q = (_p256.G * d)!;
  final x = q.x!.toBigInteger()!;
  final y = q.y!.toBigInteger()!;
  final out = Uint8List(33);
  out[0] = (y & BigInt.one) == BigInt.one ? 3 : 2;
  out.setAll(1, _bigIntToFixed(x, 32));
  return out;
}

/// Validates that `pubkeyCompressed` is a 33-byte compressed point on P-256.
bool isValidPublicKey(List<int> pubkeyCompressed) {
  if (pubkeyCompressed.length != 33) return false;
  final prefix = pubkeyCompressed[0];
  if (prefix != 2 && prefix != 3) return false;
  try {
    final point = _p256.curve.decodePoint(pubkeyCompressed);
    if (point == null || point.isInfinity) return false;
    if (point.x == null || point.y == null) return false;
    return true;
  } catch (_) {
    return false;
  }
}

/// Actor id = first 8 bytes of SHA-256(compressed public key).
Uint8List actorIdFromPublicKey(List<int> pubkeyCompressed) {
  if (pubkeyCompressed.length != 33) {
    throw const CodecException('pubkey must be 33 bytes compressed');
  }
  if (pubkeyCompressed[0] != 2 && pubkeyCompressed[0] != 3) {
    throw const CodecException('pubkey must be compressed (0x02/0x03 prefix)');
  }
  return Uint8List.sublistView(sha256(pubkeyCompressed), 0, kActorIdBytes);
}

/// Signs `message` with ECDSA P-256/SHA-256 and returns raw 64-byte `r || s`.
///
/// Deterministic (RFC 6979 style k derivation via HMAC-SHA256) so golden
/// vectors are stable across runs.
Uint8List signRawP256(List<int> privateKey32, List<int> message) {
  if (privateKey32.length != 32) {
    throw const CodecException('private key must be 32 bytes');
  }
  final d = _bytesToBigInt(privateKey32);
  if (d <= BigInt.zero || d >= _p256.n) {
    throw const CodecException('private key scalar out of range');
  }
  final signer = pc.ECDSASigner(pc.SHA256Digest(), pc.HMac(pc.SHA256Digest(), 64));
  signer.init(true, pc.PrivateKeyParameter<pc.PrivateKey>(pc.ECPrivateKey(d, _p256)));
  final signature = signer.generateSignature(Uint8List.fromList(message));
  final sig = signature as pc.ECSignature;
  final out = Uint8List(kSignatureBytes);
  out.setAll(0, _bigIntToFixed(sig.r, 32));
  out.setAll(32, _bigIntToFixed(sig.s, 32));
  return out;
}

/// Verifies a raw 64-byte `r || s` ECDSA P-256/SHA-256 signature.
bool verifyRawP256(
  List<int> pubkeyCompressed,
  List<int> message,
  List<int> signature64,
) {
  if (signature64.length != kSignatureBytes) return false;
  if (!isValidPublicKey(pubkeyCompressed)) return false;
  final r = _bytesToBigInt(signature64.sublist(0, 32));
  final s = _bytesToBigInt(signature64.sublist(32, 64));
  if (r <= BigInt.zero || r >= _p256.n) return false;
  if (s <= BigInt.zero || s >= _p256.n) return false;
  try {
    final point = _p256.curve.decodePoint(pubkeyCompressed);
    if (point == null) return false;
    final verifier = pc.ECDSASigner(pc.SHA256Digest());
    verifier.init(
      false,
      pc.PublicKeyParameter<pc.PublicKey>(pc.ECPublicKey(point, _p256)),
    );
    return verifier.verifySignature(
      Uint8List.fromList(message),
      pc.ECSignature(r, s),
    );
  } catch (_) {
    return false;
  }
}

/// Converts a strict ASN.1 DER ECDSA signature to 64-byte raw `r || s`.
///
/// Throws [CodecException] for non-canonical DER, negative integers, values
/// that do not fit in 32 bytes, or trailing bytes.
Uint8List derDecodeToRaw(List<int> der) {
  final bytes = List<int>.from(der);
  if (bytes.length < 8 || bytes.length > 72) {
    throw const CodecException('DER signature has invalid length');
  }
  if (bytes[0] != 0x30) {
    throw const CodecException('DER signature must start with SEQUENCE');
  }
  var offset = 1;
  final seqLen = _readDerLength(bytes, offset);
  offset = seqLen.next;
  if (seqLen.length != bytes.length - offset) {
    throw const CodecException('DER sequence length mismatch');
  }
  final r = _readDerInteger(bytes, offset);
  final s = _readDerInteger(bytes, r.next);
  if (s.next != bytes.length) {
    throw const CodecException('trailing bytes in DER signature');
  }
  if (r.value == null || s.value == null) {
    throw const CodecException('DER integer is negative');
  }
  final out = Uint8List(kSignatureBytes);
  try {
    out.setAll(0, _bigIntToFixed(r.value!, 32));
    out.setAll(32, _bigIntToFixed(s.value!, 32));
  } catch (_) {
    throw const CodecException('DER integer does not fit in 32 bytes');
  }
  return out;
}

/// Converts a 64-byte raw signature to canonical DER (as returned by some
/// platform keystores). Useful for interop tests.
Uint8List rawToDer(List<int> raw) {
  if (raw.length != kSignatureBytes) {
    throw const CodecException('raw signature must be 64 bytes');
  }
  final r = _derInteger(raw.sublist(0, 32));
  final s = _derInteger(raw.sublist(32, 64));
  final body = <int>[...r, ...s];
  return Uint8List.fromList([0x30, body.length, ...body]);
}

List<int> _derInteger(List<int> value32) {
  var start = 0;
  while (start < value32.length - 1 && value32[start] == 0) {
    start++;
  }
  var trimmed = value32.sublist(start);
  if (trimmed.isEmpty) trimmed = [0];
  final needsPad = (trimmed[0] & 0x80) != 0;
  return [
    0x02,
    trimmed.length + (needsPad ? 1 : 0),
    if (needsPad) 0x00,
    ...trimmed,
  ];
}

({int length, int next}) _readDerLength(List<int> bytes, int offset) {
  if (offset >= bytes.length) {
    throw const CodecException('truncated DER length');
  }
  final first = bytes[offset];
  if (first < 0x80) {
    return (length: first, next: offset + 1);
  }
  // Long-form lengths are not used by P-256 DER signatures (max 72 bytes).
  throw const CodecException('non-minimal DER length encoding');
}

({BigInt? value, int next}) _readDerInteger(List<int> bytes, int offset) {
  if (offset + 2 > bytes.length) {
    throw const CodecException('truncated DER integer');
  }
  if (bytes[offset] != 0x02) {
    throw const CodecException('expected DER INTEGER');
  }
  final len = bytes[offset + 1];
  if (len == 0 || len > 33) {
    throw const CodecException('invalid DER integer length');
  }
  if ((len & 0x80) != 0) {
    throw const CodecException('indefinite DER integer length');
  }
  final start = offset + 2;
  final end = start + len;
  if (end > bytes.length) {
    throw const CodecException('truncated DER integer value');
  }
  final slice = bytes.sublist(start, end);
  if (slice[0] & 0x80 != 0) {
    return (value: null, next: end);
  }
  if (len > 1 && slice[0] == 0x00 && (slice[1] & 0x80) == 0) {
    throw const CodecException('non-minimal DER integer');
  }
  final magnitude = slice[0] == 0x00 && len > 1 ? slice.sublist(1) : slice;
  if (magnitude.length > 32) {
    throw const CodecException('DER integer too large for P-256');
  }
  return (value: _bytesToBigInt(magnitude), next: end);
}
