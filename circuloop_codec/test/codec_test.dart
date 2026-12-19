import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:test/test.dart';

void main() {
  final seed = List<int>.generate(32, (i) => i + 1);
  final keyPair = P256Crypto.generateKeyPair(seed: Uint8List.fromList(seed));
  final actorId = P256Crypto.actorIdFromPublicKey(keyPair.publicKeyHex);
  const lotId = '0102030405060708090a0b0c';
  const otherActorId = '1112131415161718';

  group('P-256 crypto', () {
    test('golden deterministic key, actor id, signature and msg id', () {
      expect(
        keyPair.privateKeyHex,
        '0102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f21',
      );
      expect(
        keyPair.publicKeyHex,
        '04accf0106ef858fa2d919331346805a78b58bbad0b844e5c7892879146187dd'
        '2666ada781bb7f111372251a8910621f634df128ac48e381fd6ef9060731f694a4',
      );
      expect(actorId, '7f32bfc33858cbf7');

      final message = LotCreateMessage(
        actorId: actorId,
        lotId: lotId,
        grams: 10000,
        materialCode: MaterialCode.pet.code,
        grade: 2,
        contaminationBps: 50,
      );
      final signed = SignedMessage.sign(message, keyPair.privateKeyHex);

      expect(
        WireBytes.toHex(signed.body),
        '01017f32bfc33858cbf70102030405060708090a0b0c0000271001020032',
      );
      expect(signed.msgId, 'b6c9f07a2c1f6fe38d3294bc');
      expect(
        WireBytes.toHex(signed.signature),
        '7c76799f9f7c786e25e3a81ceceb270737b2c949db7e5c86f47f4617d35eb190'
        '29de0429a99290b7467b7e752f0b9541a798a7d6386442166565fab7670292af',
      );
      expect(signed.raw.length, 94);
      expect(signed.verify(keyPair.publicKeyHex), isTrue);

      final again = SignedMessage.sign(message, keyPair.privateKeyHex);
      expect(
        WireBytes.toHex(again.signature),
        WireBytes.toHex(signed.signature),
      );
    });

    test('converts DER signatures to raw and rejects DER on the wire', () {
      final signed = SignedMessage.sign(
        CreditRetireMessage(actorId: actorId, grams: 100),
        keyPair.privateKeyHex,
      );
      final der = P256Crypto.rawToDer(signed.signature);
      expect(P256Crypto.isDerSignature(der), isTrue);
      expect(
        WireBytes.toHex(P256Crypto.derDecodeToRaw(der)),
        WireBytes.toHex(signed.signature),
      );

      final derWire = Uint8List.fromList([...signed.body, ...der]);
      expect(
        () => SignedMessage.decode(derWire),
        throwsA(
          isA<CodecException>().having((e) => e.code, 'code', 'der_signature'),
        ),
      );
      // Long DER payloads are length mismatches, never silently truncated.
      final longDerWire = Uint8List.fromList([
        ...signed.body,
        ...List<int>.filled(64, 0x00),
        ...der,
      ]);
      expect(
        () => SignedMessage.decode(longDerWire),
        throwsA(isA<CodecException>()),
      );
    });

    test('rejects tampered body, wrong key and bad signature length', () {
      final signed = SignedMessage.sign(
        CreditTransferMessage(
          actorId: actorId,
          toActorId: otherActorId,
          grams: 50,
        ),
        keyPair.privateKeyHex,
      );
      final tampered = Uint8List.fromList(signed.raw);
      tampered[signed.body.length - 1] ^= 0x01;
      final decoded = SignedMessage.decode(tampered);
      expect(decoded.verify(keyPair.publicKeyHex), isFalse);
      expect(
        () => SignedMessage.decodeAndVerify(tampered, keyPair.publicKeyHex),
        throwsA(
          isA<CodecException>().having((e) => e.code, 'code', 'bad_signature'),
        ),
      );

      final other = P256Crypto.generateKeyPair(seed: Uint8List(32));
      expect(
        () => SignedMessage.decodeAndVerify(signed.raw, other.publicKeyHex),
        throwsA(
          isA<CodecException>().having((e) => e.code, 'code', 'bad_signature'),
        ),
      );

      final tooLong = Uint8List.fromList([...signed.raw, 0]);
      expect(
        () => SignedMessage.decode(tooLong),
        throwsA(
          isA<CodecException>().having((e) => e.code, 'code', 'bad_length'),
        ),
      );
    });

    test('rejects messages over the 198 byte cap', () {
      expect(maxMessageBytes, 198);
      expect(
        () => SignedMessage.decode(Uint8List(maxMessageBytes + 1)),
        throwsA(
          isA<CodecException>().having(
            (e) => e.code,
            'code',
            'message_too_large',
          ),
        ),
      );
    });
  });

  group('wire message round trips', () {
    final messages = <WireMessage>[
      LotCreateMessage(
        actorId: actorId,
        lotId: lotId,
        grams: 12500,
        materialCode: MaterialCode.cardboard.code,
        grade: 3,
        contaminationBps: 120,
      ),
      LotHandoverMessage(
        actorId: actorId,
        lotId: lotId,
        toActorId: otherActorId,
        grams: 5000,
      ),
      LotReceiveMessage(
        actorId: actorId,
        lotId: lotId,
        fromActorId: otherActorId,
        grams: 5000,
        orderId: 'a1a2a3a4a5a6a7a8a9aaabac',
      ),
      LotReceiveMessage(
        actorId: actorId,
        lotId: lotId,
        fromActorId: otherActorId,
        grams: 5000,
      ),
      LotSplitMessage(
        actorId: actorId,
        lotId: lotId,
        childLotId: '111111111111111111111111',
        grams: 250,
      ),
      LotMergeMessage(
        actorId: actorId,
        outputLotId: '222222222222222222222222',
        parent1LotId: lotId,
        parent2LotId: '333333333333333333333333',
        grams: 500,
      ),
      LotProcessMessage(
        actorId: actorId,
        inputLotId: lotId,
        outputLotId: '444444444444444444444444',
        inputGrams: 5000,
        outputGrams: 4000,
        yieldBps: 8000,
      ),
      ListingMessage(
        actorId: actorId,
        listingId: '555555555555555555555555',
        lotId: lotId,
        quantityGrams: 4000,
        pricePerKgPaise: 2500,
        expiresAt: 1900000000,
      ),
      OrderMessage(
        actorId: actorId,
        orderId: '666666666666666666666666',
        listingId: '555555555555555555555555',
        quantityGrams: 1000,
        maxPricePerKgPaise: 2500,
        expiresAt: 1900000060,
      ),
      OrderCancelMessage(actorId: actorId, orderId: '666666666666666666666666'),
      CreditMintMessage(
        actorId: actorId,
        lotId: lotId,
        grams: 4000000,
        vestingStart: 1899990000,
        vestingDurationSecs: 86400,
      ),
      CreditTransferMessage(
        actorId: actorId,
        toActorId: otherActorId,
        grams: 500000,
      ),
      CreditRetireMessage(actorId: actorId, grams: 250000),
      DisputeMessage(
        actorId: actorId,
        disputeId: '777777777777777777777777',
        orderId: '666666666666666666666666',
        reasonCode: 1,
        claimedGrams: 100,
        evidenceHash: '00112233445566778899aabbccddeeff',
      ),
      DisputeResolveMessage(
        actorId: actorId,
        disputeId: '777777777777777777777777',
        awardBuyerGrams: 900,
        awardSellerGrams: 100,
      ),
    ];

    for (final message in messages) {
      test('${message.type.wireName} survives sign/decode', () {
        final signed = SignedMessage.sign(message, keyPair.privateKeyHex);
        expect(
          signed.raw.length,
          WireMessage.expectedBodyLength(message.type) + 64,
        );
        expect(signed.raw.length, lessThanOrEqualTo(maxMessageBytes));
        final decoded = SignedMessage.decodeAndVerify(
          signed.raw,
          keyPair.publicKeyHex,
        );
        expect(decoded.msgId, signed.msgId);
        expect(WireBytes.toHex(decoded.body), WireBytes.toHex(signed.body));
        expect(decoded.message.type, message.type);
        expect(decoded.actorId, actorId);
      });
    }

    test('truncated bodies report bad_length', () {
      final signed = SignedMessage.sign(messages.first, keyPair.privateKeyHex);
      final truncated = signed.raw.sublist(0, signed.raw.length - 1);
      expect(
        () => SignedMessage.decode(truncated),
        throwsA(
          isA<CodecException>().having((e) => e.code, 'code', 'bad_length'),
        ),
      );
    });

    test('all fixed message lengths stay within wire budget', () {
      for (final type in MessageType.values) {
        expect(
          WireMessage.expectedBodyLength(type) + signatureBytes,
          lessThanOrEqualTo(maxMessageBytes),
        );
      }
    });
  });
}
