import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;

import 'bytes.dart';
import 'constants.dart';
import 'crypto.dart';

/// Base class for all wire message payloads.
///
/// Layout of every body:
///   version(1) | type(1) | actorId(8) | type-specific fields...
/// The signed wire message is `body || rawSignature(64)` and must be at most
/// [maxMessageBytes] bytes. `msgId` is the first [msgIdBytes] bytes of
/// SHA-256(body).
sealed class WireMessage {
  const WireMessage();

  MessageType get type;
  String get actorId;

  Uint8List encodeBody();

  static int expectedBodyLength(MessageType type) {
    return switch (type) {
      MessageType.lotCreate => 30,
      MessageType.lotHandover => 34,
      MessageType.lotReceive => 46,
      MessageType.lotSplit => 38,
      MessageType.lotMerge => 50,
      MessageType.lotProcess => 44,
      MessageType.listing => 50,
      MessageType.order => 50,
      MessageType.orderCancel => 22,
      MessageType.creditMint => 38,
      MessageType.creditTransfer => 22,
      MessageType.creditRetire => 14,
      MessageType.dispute => 55,
      MessageType.disputeResolve => 30,
    };
  }

  static WireWriter _writer(MessageType type, String actorId) {
    final writer = WireWriter()
      ..u8(wireVersion)
      ..u8(type.code)
      ..fixedHex(actorId, actorIdBytes, 'actor_id');
    return writer;
  }

  static WireMessage decodeBody(Uint8List body, {bool checkLength = true}) {
    if (body.length > maxMessageBytes) {
      throw CodecException(
        'message_too_large',
        'message body exceeds $maxMessageBytes bytes',
      );
    }
    final reader = WireReader(body);
    final version = reader.u8('version');
    if (version != wireVersion) {
      throw CodecException(
        'unsupported_version',
        'unsupported wire version $version',
      );
    }
    final type = MessageType.fromCode(reader.u8('type'));
    if (checkLength && body.length != expectedBodyLength(type)) {
      throw CodecException(
        'bad_length',
        '${type.wireName} body must be ${expectedBodyLength(type)} bytes, got ${body.length}',
      );
    }
    final actorId = reader.fixedHex(actorIdBytes, 'actor_id');
    final WireMessage message = switch (type) {
      MessageType.lotCreate => LotCreateMessage(
        actorId: actorId,
        lotId: reader.fixedHex(lotIdBytes, 'lot_id'),
        grams: reader.u32('grams'),
        materialCode: reader.u8('material_code'),
        grade: reader.u8('grade'),
        contaminationBps: reader.u16('contamination_bps'),
      ),
      MessageType.lotHandover => LotHandoverMessage(
        actorId: actorId,
        lotId: reader.fixedHex(lotIdBytes, 'lot_id'),
        toActorId: reader.fixedHex(actorIdBytes, 'to_actor_id'),
        grams: reader.u32('grams'),
      ),
      MessageType.lotReceive => LotReceiveMessage(
        actorId: actorId,
        lotId: reader.fixedHex(lotIdBytes, 'lot_id'),
        fromActorId: reader.fixedHex(actorIdBytes, 'from_actor_id'),
        grams: reader.u32('grams'),
        orderId: _decodeOptionalId12(
          reader.fixedHex(entityIdBytes, 'order_id'),
        ),
      ),
      MessageType.lotSplit => LotSplitMessage(
        actorId: actorId,
        lotId: reader.fixedHex(lotIdBytes, 'lot_id'),
        childLotId: reader.fixedHex(lotIdBytes, 'child_lot_id'),
        grams: reader.u32('grams'),
      ),
      MessageType.lotMerge => LotMergeMessage(
        actorId: actorId,
        outputLotId: reader.fixedHex(lotIdBytes, 'output_lot_id'),
        parent1LotId: reader.fixedHex(lotIdBytes, 'parent1_lot_id'),
        parent2LotId: reader.fixedHex(lotIdBytes, 'parent2_lot_id'),
        grams: reader.u32('grams'),
      ),
      MessageType.lotProcess => LotProcessMessage(
        actorId: actorId,
        inputLotId: reader.fixedHex(lotIdBytes, 'input_lot_id'),
        outputLotId: reader.fixedHex(lotIdBytes, 'output_lot_id'),
        inputGrams: reader.u32('input_grams'),
        outputGrams: reader.u32('output_grams'),
        yieldBps: reader.u16('yield_bps'),
      ),
      MessageType.listing => ListingMessage(
        actorId: actorId,
        listingId: reader.fixedHex(entityIdBytes, 'listing_id'),
        lotId: reader.fixedHex(lotIdBytes, 'lot_id'),
        quantityGrams: reader.u32('quantity_grams'),
        pricePerKgPaise: reader.u32('price_per_kg_paise'),
        expiresAt: reader.u64('expires_at'),
      ),
      MessageType.order => OrderMessage(
        actorId: actorId,
        orderId: reader.fixedHex(entityIdBytes, 'order_id'),
        listingId: reader.fixedHex(entityIdBytes, 'listing_id'),
        quantityGrams: reader.u32('quantity_grams'),
        maxPricePerKgPaise: reader.u32('max_price_per_kg_paise'),
        expiresAt: reader.u64('expires_at'),
      ),
      MessageType.orderCancel => OrderCancelMessage(
        actorId: actorId,
        orderId: reader.fixedHex(entityIdBytes, 'order_id'),
      ),
      MessageType.creditMint => CreditMintMessage(
        actorId: actorId,
        lotId: reader.fixedHex(lotIdBytes, 'lot_id'),
        grams: reader.u32('grams'),
        vestingStart: reader.u64('vesting_start'),
        vestingDurationSecs: reader.u32('vesting_duration_secs'),
      ),
      MessageType.creditTransfer => CreditTransferMessage(
        actorId: actorId,
        toActorId: reader.fixedHex(actorIdBytes, 'to_actor_id'),
        grams: reader.u32('grams'),
      ),
      MessageType.creditRetire => CreditRetireMessage(
        actorId: actorId,
        grams: reader.u32('grams'),
      ),
      MessageType.dispute => DisputeMessage(
        actorId: actorId,
        disputeId: reader.fixedHex(entityIdBytes, 'dispute_id'),
        orderId: reader.fixedHex(entityIdBytes, 'order_id'),
        reasonCode: reader.u8('reason_code'),
        claimedGrams: reader.u32('claimed_grams'),
        evidenceHash: reader.fixedHex(16, 'evidence_hash'),
      ),
      MessageType.disputeResolve => DisputeResolveMessage(
        actorId: actorId,
        disputeId: reader.fixedHex(entityIdBytes, 'dispute_id'),
        awardBuyerGrams: reader.u32('award_buyer_grams'),
        awardSellerGrams: reader.u32('award_seller_grams'),
      ),
    };
    reader.expectEnd();
    return message;
  }
}

String? _decodeOptionalId12(String value) =>
    value == '000000000000000000000000' ? null : value;

int _positiveGrams(int value, String name) {
  if (value <= 0) {
    throw CodecException('bad_$name', '$name must be greater than zero');
  }
  return value;
}

int _positivePrice(int value, String name) {
  if (value <= 0) {
    throw CodecException('bad_$name', '$name must be greater than zero');
  }
  return value;
}

class LotCreateMessage extends WireMessage {
  LotCreateMessage({
    required String actorId,
    required String lotId,
    required this.grams,
    required this.materialCode,
    required this.grade,
    required this.contaminationBps,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       lotId = WireBytes.id12(lotId, 'lot_id') {
    _positiveGrams(grams, 'grams');
    MaterialCode.fromCode(materialCode);
    if (grade < 1 || grade > 4) {
      throw CodecException('bad_grade', 'grade must be 1..4');
    }
    if (contaminationBps < 0 || contaminationBps > 10000) {
      throw CodecException(
        'bad_contamination',
        'contaminationBps must be 0..10000',
      );
    }
  }

  @override
  final String actorId;
  final String lotId;
  final int grams;
  final int materialCode;
  final int grade;
  final int contaminationBps;

  @override
  MessageType get type => MessageType.lotCreate;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(lotId, lotIdBytes, 'lot_id')
            ..u32(grams)
            ..u8(materialCode)
            ..u8(grade)
            ..u16(contaminationBps))
          .takeBytes();
}

class LotHandoverMessage extends WireMessage {
  LotHandoverMessage({
    required String actorId,
    required String lotId,
    required String toActorId,
    required this.grams,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       lotId = WireBytes.id12(lotId, 'lot_id'),
       toActorId = WireBytes.id8(toActorId, 'to_actor_id') {
    _positiveGrams(grams, 'grams');
    if (this.actorId == this.toActorId) {
      throw CodecException('bad_actor', 'handover recipient cannot be sender');
    }
  }

  @override
  final String actorId;
  final String lotId;
  final String toActorId;
  final int grams;

  @override
  MessageType get type => MessageType.lotHandover;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(lotId, lotIdBytes, 'lot_id')
            ..fixedHex(toActorId, actorIdBytes, 'to_actor_id')
            ..u32(grams))
          .takeBytes();
}

class LotReceiveMessage extends WireMessage {
  LotReceiveMessage({
    required String actorId,
    required String lotId,
    required String fromActorId,
    required this.grams,
    String? orderId,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       lotId = WireBytes.id12(lotId, 'lot_id'),
       fromActorId = WireBytes.id8(fromActorId, 'from_actor_id'),
       orderId = orderId == null ? null : WireBytes.id12(orderId, 'order_id') {
    _positiveGrams(grams, 'grams');
    if (this.actorId == this.fromActorId) {
      throw CodecException('bad_actor', 'receiver cannot equal sender');
    }
  }

  @override
  final String actorId;
  final String lotId;
  final String fromActorId;
  final int grams;
  final String? orderId;

  @override
  MessageType get type => MessageType.lotReceive;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(lotId, lotIdBytes, 'lot_id')
            ..fixedHex(fromActorId, actorIdBytes, 'from_actor_id')
            ..u32(grams)
            ..fixedHex(
              orderId ?? '000000000000000000000000',
              entityIdBytes,
              'order_id',
            ))
          .takeBytes();
}

class LotSplitMessage extends WireMessage {
  LotSplitMessage({
    required String actorId,
    required String lotId,
    required String childLotId,
    required this.grams,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       lotId = WireBytes.id12(lotId, 'lot_id'),
       childLotId = WireBytes.id12(childLotId, 'child_lot_id') {
    _positiveGrams(grams, 'grams');
    if (this.lotId == this.childLotId) {
      throw CodecException('bad_lot', 'child lot must differ from parent');
    }
  }

  @override
  final String actorId;
  final String lotId;
  final String childLotId;
  final int grams;

  @override
  MessageType get type => MessageType.lotSplit;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(lotId, lotIdBytes, 'lot_id')
            ..fixedHex(childLotId, lotIdBytes, 'child_lot_id')
            ..u32(grams))
          .takeBytes();
}

class LotMergeMessage extends WireMessage {
  LotMergeMessage({
    required String actorId,
    required String outputLotId,
    required String parent1LotId,
    required String parent2LotId,
    required this.grams,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       outputLotId = WireBytes.id12(outputLotId, 'output_lot_id'),
       parent1LotId = WireBytes.id12(parent1LotId, 'parent1_lot_id'),
       parent2LotId = WireBytes.id12(parent2LotId, 'parent2_lot_id') {
    _positiveGrams(grams, 'grams');
    if (this.parent1LotId == this.parent2LotId) {
      throw CodecException('bad_lot', 'merge parents must be distinct');
    }
  }

  @override
  final String actorId;
  final String outputLotId;
  final String parent1LotId;
  final String parent2LotId;
  final int grams;

  @override
  MessageType get type => MessageType.lotMerge;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(outputLotId, lotIdBytes, 'output_lot_id')
            ..fixedHex(parent1LotId, lotIdBytes, 'parent1_lot_id')
            ..fixedHex(parent2LotId, lotIdBytes, 'parent2_lot_id')
            ..u32(grams))
          .takeBytes();
}

class LotProcessMessage extends WireMessage {
  LotProcessMessage({
    required String actorId,
    required String inputLotId,
    required String outputLotId,
    required this.inputGrams,
    required this.outputGrams,
    required this.yieldBps,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       inputLotId = WireBytes.id12(inputLotId, 'input_lot_id'),
       outputLotId = WireBytes.id12(outputLotId, 'output_lot_id') {
    _positiveGrams(inputGrams, 'input_grams');
    _positiveGrams(outputGrams, 'output_grams');
    if (yieldBps <= 0 || yieldBps > 10000) {
      throw CodecException('bad_yield', 'yieldBps must be 1..10000');
    }
    if (this.inputLotId == this.outputLotId) {
      throw CodecException('bad_lot', 'output lot must differ from input lot');
    }
  }

  @override
  final String actorId;
  final String inputLotId;
  final String outputLotId;
  final int inputGrams;
  final int outputGrams;
  final int yieldBps;

  @override
  MessageType get type => MessageType.lotProcess;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(inputLotId, lotIdBytes, 'input_lot_id')
            ..fixedHex(outputLotId, lotIdBytes, 'output_lot_id')
            ..u32(inputGrams)
            ..u32(outputGrams)
            ..u16(yieldBps))
          .takeBytes();
}

class ListingMessage extends WireMessage {
  ListingMessage({
    required String actorId,
    required String listingId,
    required String lotId,
    required this.quantityGrams,
    required this.pricePerKgPaise,
    required this.expiresAt,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       listingId = WireBytes.id12(listingId, 'listing_id'),
       lotId = WireBytes.id12(lotId, 'lot_id') {
    _positiveGrams(quantityGrams, 'quantity_grams');
    _positivePrice(pricePerKgPaise, 'price_per_kg_paise');
    if (expiresAt <= 0) {
      throw CodecException('bad_expiry', 'expiresAt must be positive');
    }
  }

  @override
  final String actorId;
  final String listingId;
  final String lotId;
  final int quantityGrams;
  final int pricePerKgPaise;
  final int expiresAt;

  @override
  MessageType get type => MessageType.listing;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(listingId, entityIdBytes, 'listing_id')
            ..fixedHex(lotId, lotIdBytes, 'lot_id')
            ..u32(quantityGrams)
            ..u32(pricePerKgPaise)
            ..u64(expiresAt))
          .takeBytes();
}

class OrderMessage extends WireMessage {
  OrderMessage({
    required String actorId,
    required String orderId,
    required String listingId,
    required this.quantityGrams,
    required this.maxPricePerKgPaise,
    required this.expiresAt,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       orderId = WireBytes.id12(orderId, 'order_id'),
       listingId = WireBytes.id12(listingId, 'listing_id') {
    _positiveGrams(quantityGrams, 'quantity_grams');
    _positivePrice(maxPricePerKgPaise, 'max_price_per_kg_paise');
    if (expiresAt <= 0) {
      throw CodecException('bad_expiry', 'expiresAt must be positive');
    }
  }

  @override
  final String actorId;
  final String orderId;
  final String listingId;
  final int quantityGrams;
  final int maxPricePerKgPaise;
  final int expiresAt;

  @override
  MessageType get type => MessageType.order;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(orderId, entityIdBytes, 'order_id')
            ..fixedHex(listingId, entityIdBytes, 'listing_id')
            ..u32(quantityGrams)
            ..u32(maxPricePerKgPaise)
            ..u64(expiresAt))
          .takeBytes();
}

class OrderCancelMessage extends WireMessage {
  OrderCancelMessage({required String actorId, required String orderId})
    : actorId = WireBytes.id8(actorId, 'actor_id'),
      orderId = WireBytes.id12(orderId, 'order_id');

  @override
  final String actorId;
  final String orderId;

  @override
  MessageType get type => MessageType.orderCancel;

  @override
  Uint8List encodeBody() => (WireMessage._writer(
    type,
    actorId,
  )..fixedHex(orderId, entityIdBytes, 'order_id')).takeBytes();
}

class CreditMintMessage extends WireMessage {
  CreditMintMessage({
    required String actorId,
    required String lotId,
    required this.grams,
    required this.vestingStart,
    required this.vestingDurationSecs,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       lotId = WireBytes.id12(lotId, 'lot_id') {
    _positiveGrams(grams, 'grams');
    if (vestingStart < 0) {
      throw CodecException('bad_vesting', 'vestingStart must be non-negative');
    }
  }

  @override
  final String actorId;
  final String lotId;
  final int grams;
  final int vestingStart;
  final int vestingDurationSecs;

  @override
  MessageType get type => MessageType.creditMint;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(lotId, lotIdBytes, 'lot_id')
            ..u32(grams)
            ..u64(vestingStart)
            ..u32(vestingDurationSecs))
          .takeBytes();
}

class CreditTransferMessage extends WireMessage {
  CreditTransferMessage({
    required String actorId,
    required String toActorId,
    required this.grams,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       toActorId = WireBytes.id8(toActorId, 'to_actor_id') {
    _positiveGrams(grams, 'grams');
    if (this.actorId == this.toActorId) {
      throw CodecException('bad_actor', 'transfer recipient cannot be sender');
    }
  }

  @override
  final String actorId;
  final String toActorId;
  final int grams;

  @override
  MessageType get type => MessageType.creditTransfer;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(toActorId, actorIdBytes, 'to_actor_id')
            ..u32(grams))
          .takeBytes();
}

class CreditRetireMessage extends WireMessage {
  CreditRetireMessage({required String actorId, required this.grams})
    : actorId = WireBytes.id8(actorId, 'actor_id') {
    _positiveGrams(grams, 'grams');
  }

  @override
  final String actorId;
  final int grams;

  @override
  MessageType get type => MessageType.creditRetire;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)..u32(grams)).takeBytes();
}

class DisputeMessage extends WireMessage {
  DisputeMessage({
    required String actorId,
    required String disputeId,
    required String orderId,
    required this.reasonCode,
    required this.claimedGrams,
    required String evidenceHash,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       disputeId = WireBytes.id12(disputeId, 'dispute_id'),
       orderId = WireBytes.id12(orderId, 'order_id'),
       evidenceHash = WireBytes.normalizeFixedHex(
         evidenceHash,
         bytes: 16,
         name: 'evidence_hash',
       ) {
    if (reasonCode < 1 || reasonCode > 255) {
      throw CodecException('bad_reason', 'reasonCode must be 1..255');
    }
    if (claimedGrams < 0 || claimedGrams > 0xffffffff) {
      throw CodecException('bad_claimed', 'claimedGrams out of range');
    }
  }

  @override
  final String actorId;
  final String disputeId;
  final String orderId;
  final int reasonCode;
  final int claimedGrams;
  final String evidenceHash;

  @override
  MessageType get type => MessageType.dispute;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(disputeId, entityIdBytes, 'dispute_id')
            ..fixedHex(orderId, entityIdBytes, 'order_id')
            ..u8(reasonCode)
            ..u32(claimedGrams)
            ..fixedHex(evidenceHash, 16, 'evidence_hash'))
          .takeBytes();
}

class DisputeResolveMessage extends WireMessage {
  DisputeResolveMessage({
    required String actorId,
    required String disputeId,
    required this.awardBuyerGrams,
    required this.awardSellerGrams,
  }) : actorId = WireBytes.id8(actorId, 'actor_id'),
       disputeId = WireBytes.id12(disputeId, 'dispute_id');

  @override
  final String actorId;
  final String disputeId;
  final int awardBuyerGrams;
  final int awardSellerGrams;

  @override
  MessageType get type => MessageType.disputeResolve;

  @override
  Uint8List encodeBody() =>
      (WireMessage._writer(type, actorId)
            ..fixedHex(disputeId, entityIdBytes, 'dispute_id')
            ..u32(awardBuyerGrams)
            ..u32(awardSellerGrams))
          .takeBytes();
}

/// A decoded signed wire message: raw body + last 64 bytes raw signature.
class SignedMessage {
  SignedMessage._({
    required this.message,
    required this.body,
    required this.signature,
    required this.raw,
    required this.msgId,
  });

  final WireMessage message;
  final Uint8List body;
  final Uint8List signature;
  final Uint8List raw;

  /// 24 hex characters: first [msgIdBytes] bytes of SHA-256(body).
  final String msgId;

  MessageType get type => message.type;
  String get actorId => message.actorId;

  /// Verifies the raw signature against a 65-byte uncompressed P-256 key.
  bool verify(String publicKeyHex) => P256Crypto.verifyBody(
    body: body,
    signature: signature,
    publicKeyHex: publicKeyHex,
  );

  static String msgIdOfBody(List<int> body) {
    final digest = crypto.sha256.convert(body).bytes;
    return WireBytes.toHex(digest.sublist(0, msgIdBytes));
  }

  /// Builds and signs a message with a 32-byte private key hex string.
  static SignedMessage sign(WireMessage message, String privateKeyHex) {
    final body = message.encodeBody();
    final signature = P256Crypto.signBody(body, privateKeyHex);
    final raw = Uint8List(body.length + signature.length)
      ..setRange(0, body.length, body)
      ..setRange(body.length, body.length + signature.length, signature);
    if (raw.length > maxMessageBytes) {
      throw CodecException(
        'message_too_large',
        'signed message is ${raw.length} bytes; max is $maxMessageBytes',
      );
    }
    return SignedMessage._(
      message: message,
      body: body,
      signature: signature,
      raw: raw,
      msgId: msgIdOfBody(body),
    );
  }

  /// Decodes signed bytes, enforcing the size limit, exact body layout and
  /// raw 64-byte signature. DER signatures are explicitly rejected.
  static SignedMessage decode(List<int> bytes) {
    final raw = bytes is Uint8List
        ? Uint8List.fromList(bytes)
        : Uint8List.fromList(bytes);
    if (raw.length > maxMessageBytes) {
      throw CodecException(
        'message_too_large',
        'signed message is ${raw.length} bytes; max is $maxMessageBytes',
      );
    }
    if (raw.length < 10) {
      throw CodecException('bad_length', 'message is shorter than header');
    }
    final version = raw[0];
    if (version != wireVersion) {
      throw CodecException(
        'unsupported_version',
        'unsupported wire version $version',
      );
    }
    final type = MessageType.fromCode(raw[1]);
    final expectedBody = WireMessage.expectedBodyLength(type);
    final expectedTotal = expectedBody + signatureBytes;
    if (raw.length != expectedTotal) {
      // If the tail after a well-formed body parses as a DER signature,
      // report the specific Android-keystore mistake.
      final tailStart = expectedBody;
      if (raw.length > tailStart) {
        final tail = raw.sublist(tailStart);
        if (tail.isNotEmpty && tail[0] == 0x30) {
          try {
            P256Crypto.derDecodeToRaw(tail);
            throw CodecException(
              'der_signature',
              'DER signatures are not accepted; send raw 64-byte r||s',
            );
          } on CodecException catch (error) {
            if (error.code == 'der_signature') rethrow;
          }
        }
      }
      throw CodecException(
        'bad_length',
        '${type.wireName} must be $expectedTotal bytes signed, got ${raw.length}',
      );
    }
    final body = Uint8List.sublistView(raw, 0, expectedBody);
    final signature = Uint8List.sublistView(raw, expectedBody);
    if (signature.length != signatureBytes) {
      throw CodecException(
        'bad_signature_length',
        'signature must be $signatureBytes bytes',
      );
    }
    if (P256Crypto.isDerSignature(signature)) {
      throw CodecException(
        'der_signature',
        'DER signatures are not accepted; send raw 64-byte r||s',
      );
    }
    final message = WireMessage.decodeBody(Uint8List.fromList(body));
    return SignedMessage._(
      message: message,
      body: Uint8List.fromList(body),
      signature: Uint8List.fromList(signature),
      raw: raw,
      msgId: msgIdOfBody(body),
    );
  }

  /// Decodes and verifies against [publicKeyHex].
  static SignedMessage decodeAndVerify(List<int> bytes, String publicKeyHex) {
    final signed = decode(bytes);
    if (!signed.verify(publicKeyHex)) {
      throw CodecException('bad_signature', 'signature verification failed');
    }
    return signed;
  }
}
