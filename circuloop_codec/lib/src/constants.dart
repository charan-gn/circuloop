/// Wire and cryptographic constants shared by the Part A ledger and Part B
/// economy.
library;

/// A single signed message may never exceed this many bytes.
const int maxMessageBytes = 198;

/// SHA-256 body prefix used as the message id.
const int msgIdBytes = 12;

/// Actor ids are 8 bytes.
const int actorIdBytes = 8;

/// Lot ids are 12 bytes.
const int lotIdBytes = 12;

/// Economy entity ids are 12 bytes.
const int entityIdBytes = 12;

/// Raw ECDSA P-256 signatures are r || s, 32 bytes each.
const int signatureBytes = 64;

/// Version tag at the start of every message body.
const int wireVersion = 1;

/// P-256 field/scalar size in bytes.
const int p256ScalarBytes = 32;

/// Wire message types.
///
/// Part A lot messages occupy 0x01..0x06. Part B economy messages start at
/// 0x10. Settlement itself is a derived effect of LOT_RECEIVE referencing an
/// order, so there is no standalone settlement message on the wire.
enum MessageType {
  lotCreate(0x01, 'LOT_CREATE'),
  lotHandover(0x02, 'LOT_HANDOVER'),
  lotReceive(0x03, 'LOT_RECEIVE'),
  lotSplit(0x04, 'LOT_SPLIT'),
  lotMerge(0x05, 'LOT_MERGE'),
  lotProcess(0x06, 'LOT_PROCESS'),
  listing(0x10, 'LISTING'),
  order(0x11, 'ORDER'),
  orderCancel(0x12, 'ORDER_CANCEL'),
  creditMint(0x13, 'CREDIT_MINT'),
  creditTransfer(0x14, 'CREDIT_TRANSFER'),
  creditRetire(0x15, 'CREDIT_RETIRE'),
  dispute(0x16, 'DISPUTE'),
  disputeResolve(0x17, 'DISPUTE_RESOLVE');

  const MessageType(this.code, this.wireName);

  final int code;
  final String wireName;

  static MessageType fromCode(int code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    throw CodecException('unknown_message_type', 'unknown message type $code');
  }

  static MessageType fromName(String name) {
    for (final value in values) {
      if (value.wireName == name) return value;
    }
    throw CodecException('unknown_message_type', 'unknown message type $name');
  }
}

/// Stable material codes used on the wire.
enum MaterialCode {
  pet(1, 'PET'),
  cardboard(2, 'CARDBOARD'),
  metal(3, 'METAL'),
  eWaste(4, 'EWASTE'),
  usedCookingOil(5, 'USED_COOKING_OIL'),
  textiles(6, 'TEXTILES'),
  furniture(7, 'FURNITURE'),
  agriResidue(8, 'AGRI_RESIDUE'),
  mixed(255, 'MIXED');

  const MaterialCode(this.code, this.wireName);

  final int code;
  final String wireName;

  static MaterialCode fromCode(int code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    throw CodecException('unknown_material', 'unknown material code $code');
  }
}

/// Codec validation failure with a stable machine-readable code.
class CodecException implements Exception {
  CodecException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'CodecException($code): $message';
}
