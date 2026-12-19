import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:test/test.dart';

Object? _jsonSafe(Object? value) {
  if (value is Uint8List) return hexEncode(value);
  if (value is List) return [for (final e in value) _jsonSafe(e)];
  if (value is Map) {
    return {
      for (final e in value.entries) e.key.toString(): _jsonSafe(e.value),
    };
  }
  return value;
}

void main() {
  group('golden vectors', () {
    final doc = jsonDecode(File('test/golden_vectors.json').readAsStringSync())
        as Map<String, dynamic>;
    final vectors = (doc['vectors'] as List).cast<Map<String, dynamic>>();

    test('cover every message type', () {
      expect(vectors.map((v) => v['type']).toSet(), kMessageTypeNames.keys.toSet());
      expect(vectors.length, kMessageTypeNames.length);
    });

    for (final vector in vectors) {
      final name = vector['name'] as String;
      test('$name round-trips and verifies', () {
        final type = vector['type'] as int;
        final signedBytes = hexDecode(vector['signedMessageHex'] as String);
        final unsignedBytes = hexDecode(vector['unsignedHex'] as String);
        final bodyBytes = hexDecode(vector['bodyHex'] as String);
        final msgIdHex = vector['msgIdHex'] as String;
        final pubkey = hexDecode(vector['signerPubkeyHex'] as String);
        final toIdHex = vector['toIdHex'] as String?;

        expect(signedBytes.length, lessThanOrEqualTo(kMaxMessageBytes));
        expect(unsignedBytes.length, lessThanOrEqualTo(kMaxMessageBytes - 64));
        expect(bodyBytes.length, lessThanOrEqualTo(kMaxBodyBytes));

        final message = decode(signedBytes);
        expect(message.version, kProtocolVersion);
        expect(message.type, type);
        expect(message.ts, vector['ts']);
        expect(message.flags, vector['flags']);
        expect(message.ledgerSigned, kLedgerSignedTypes.contains(type));
        expect(hexEncode(message.fromId), hexEncode(actorIdFromPublicKey(pubkey)));
        expect(message.toId == null ? null : hexEncode(message.toId!), toIdHex);
        expect(hexEncode(message.body), vector['bodyHex']);
        expect(hexEncode(message.unsignedBytes()), vector['unsignedHex']);
        expect(hexEncode(message.id), msgIdHex);
        expect(hexEncode(msgId(signedBytes)), msgIdHex);
        expect(hexEncode(msgId(unsignedBytes)), msgIdHex);
        expect(message.toBytes(), signedBytes);

        // Typed body decodes to the same field map as the vector.
        final decodedBody = _jsonSafe(decodeBody(type, bodyBytes));
        expect(jsonEncode(decodedBody), jsonEncode(_jsonSafe(vector['body'])));

        // The frame is deterministic: re-signing reproduces the golden bytes.
        final privateKey = hexDecode(vector['signerPrivateKeyHex'] as String);
        final resigned = signMessage(message: message, privateKey32: privateKey);
        expect(hexEncode(resigned), vector['signedMessageHex']);

        // Signature checks.
        expect(verify(pubkey, signedBytes), isTrue);
        final otherKey = hexDecode('44' * 32);
        expect(verify(publicKeyFromPrivateKey(otherKey), signedBytes), isFalse);

        // Any tampering invalidates the signature.
        final tampered = Uint8List.fromList(signedBytes);
        tampered[7] ^= 0x01; // fromId
        expect(verify(pubkey, tampered), isFalse);
        final tamperedBody = Uint8List.fromList(signedBytes);
        tamperedBody[tamperedBody.length - 64 - 1] ^= 0x01;
        expect(verify(pubkey, tamperedBody), isFalse);
        final tamperedSig = Uint8List.fromList(signedBytes);
        tamperedSig[tamperedSig.length - 1] ^= 0x01;
        expect(verify(pubkey, tamperedSig), isFalse);
      });
    }
  });

  group('frame validation', () {
    final key = hexDecode('11' * 32);
    final pubkey = publicKeyFromPrivateKey(key);
    final actorId = actorIdFromPublicKey(pubkey);
    final body = lotCreateBody(
      material: 0,
      condition: 0,
      grade: 1,
      contaminationBps: 100,
      weightG: 1000,
    );

    Uint8List signedFrame({int ts = 1795000000}) {
      final msg = CirculoopMessage(
        type: kTypeLotCreate,
        ts: ts,
        fromId: actorId,
        body: body,
        toId: actorId,
      );
      return signMessage(message: msg, privateKey32: key);
    }

    test('198-byte ceiling with toId and 110-byte body', () {
      final bigBody = Uint8List(kMaxBodyBytes);
      final msg = CirculoopMessage(
        type: kTypeLotCreate,
        ts: 1,
        fromId: actorId,
        toId: actorId,
        body: bigBody,
        signature: Uint8List(kSignatureBytes)..fillRange(0, kSignatureBytes, 1),
      );
      final encoded = encode(msg);
      expect(encoded.length, kMaxMessageBytes);
      expect(decode(encoded).body.length, kMaxBodyBytes);
    });

    test('rejects bodies over 110 bytes and messages over 198', () {
      expect(
        () => encodeUnsigned(
          type: kTypeLotCreate,
          ts: 1,
          fromId: actorId,
          toId: actorId,
          body: Uint8List(kMaxBodyBytes + 1),
        ),
        throwsA(isA<CodecException>()),
      );
      expect(() => decode(Uint8List(kMaxMessageBytes + 1)),
          throwsA(isA<CodecException>()));
    });

    test('rejects DER-encoded signatures at the frame boundary', () {
      final frame = signedFrame();
      final sigRaw = frame.sublist(frame.length - 64);
      final der = rawToDer(sigRaw);
      expect(der.length, inInclusiveRange(70, 72));
      final withDer = Uint8List.fromList([...frame.sublist(0, frame.length - 64), ...der]);
      expect(withDer.length, lessThanOrEqualTo(kMaxMessageBytes));
      expect(() => decode(withDer), throwsA(isA<CodecException>()));
      expect(verify(pubkey, withDer), isFalse);
    });

    test('derDecodeToRaw converts canonical DER and rejects malformed DER', () {
      final frame = signedFrame();
      final raw = frame.sublist(frame.length - 64);
      final der = rawToDer(raw);
      expect(hexEncode(derDecodeToRaw(der)), hexEncode(raw));
      expect(() => derDecodeToRaw([0x30, 0x00]), throwsA(isA<CodecException>()));
      expect(
        () => derDecodeToRaw([...der, 0x00]),
        throwsA(isA<CodecException>()),
      );
      expect(
        () => derDecodeToRaw([0x31, ...der.sublist(1)]),
        throwsA(isA<CodecException>()),
      );
      final neg = List<int>.from(der)..[4] = 0x80;
      expect(() => derDecodeToRaw(neg), throwsA(isA<CodecException>()));
    });

    test('rejects bad version, reserved flags, unknown type, zero signature', () {
      final frame = signedFrame();
      final badVersion = Uint8List.fromList(frame)..[0] = 2;
      expect(() => decode(badVersion), throwsA(isA<CodecException>()));

      final badFlags = Uint8List.fromList(frame)..[2] |= 0x04;
      expect(() => decode(badFlags), throwsA(isA<CodecException>()));

      final badType = Uint8List.fromList(frame)..[1] = 0x7F;
      expect(() => decode(badType), throwsA(isA<CodecException>()));

      final zeroSig = Uint8List.fromList(frame);
      zeroSig.fillRange(zeroSig.length - 64, zeroSig.length, 0);
      expect(() => decode(zeroSig), throwsA(isA<CodecException>()));

      final truncated = Uint8List.fromList(frame.sublist(0, frame.length - 3));
      expect(() => decode(truncated), throwsA(isA<CodecException>()));
    });

    test('rejects mismatched bodyLen/declared length', () {
      final frame = signedFrame();
      final badLen = Uint8List.fromList(frame);
      badLen[15 + 8] = badLen[15 + 8] + 1; // bodyLen (hasTo header)
      expect(() => decode(badLen), throwsA(isA<CodecException>()));
    });

    test('bad signature is rejected', () {
      final frame = signedFrame();
      final signature = frame.sublist(frame.length - 64);
      // Swap r and s halves: still 64 bytes but wrong signature.
      final swapped = Uint8List.fromList([
        ...frame.sublist(0, frame.length - 64),
        ...signature.sublist(32),
        ...signature.sublist(0, 32),
      ]);
      expect(verify(pubkey, swapped), isFalse);
    });

    test('actor id and msgId follow the spec formulas', () {
      expect(actorId.length, 8);
      expect(actorId, sha256(pubkey).sublist(0, 8));
      final message = CirculoopMessage(
        type: kTypeLotCreate,
        ts: 123,
        fromId: actorId,
        body: body,
      );
      final unsigned = message.unsignedBytes();
      expect(hexEncode(message.id), hexEncode(sha256(unsigned).sublist(0, 12)));
      expect(hexEncode(msgId(unsigned)), hexEncode(message.id));
    });

    test('body decode rejects trailing bytes and malformed counts', () {
      expect(
        () => decodeBody(kTypeLotCreate, [...body, 0]),
        throwsA(isA<CodecException>()),
      );
      expect(
        () => decodeBody(
          kTypeLotSplit,
          [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1],
        ),
        throwsA(isA<CodecException>()),
      );
      expect(
        () => decodeBody(
          kTypeLotProcess,
          [1, ...List<int>.filled(12, 0), 0],
        ),
        throwsA(isA<CodecException>()),
      );
    });
  });
}
