import 'dart:convert';
import 'dart:typed_data';

import 'constants.dart';
import 'crypto.dart';
import 'hex.dart';

/// A decoded (or to-be-encoded) CircuLoop wire message.
class CirculoopMessage {
  final int version;
  final int type;
  final int flags;
  final int ts;
  final Uint8List fromId;
  final Uint8List? toId;
  final Uint8List body;
  final Uint8List? signature;

  CirculoopMessage({
    required this.type,
    required this.ts,
    required List<int> fromId,
    required List<int> body,
    List<int>? toId,
    this.flags = 0,
    List<int>? signature,
    this.version = kProtocolVersion,
  })  : fromId = Uint8List.fromList(fromId),
        toId = toId == null ? null : Uint8List.fromList(toId),
        body = Uint8List.fromList(body),
        signature = signature == null ? null : Uint8List.fromList(signature);

  bool get hasTo => (flags & kFlagHasTo) != 0;
  bool get ledgerSigned => (flags & kFlagLedgerSigned) != 0;

  /// The bytes covered by the signature: the full frame without the 64-byte
  /// signature suffix.
  Uint8List unsignedBytes() => encodeUnsignedFromMessage(this);

  /// The 12-byte message id: first 12 bytes of SHA-256(unsigned bytes).
  Uint8List get id => messageIdFromUnsigned(unsignedBytes());

  /// Complete frame bytes (with signature when present).
  Uint8List toBytes() => encode(this);

  /// Decodes and validates the type-specific body.
  Map<String, dynamic> decodedBody() => decodeBody(type, body);
}

/// Encodes the unsigned prefix of a frame. Flags bit0 is derived from [toId].
Uint8List encodeUnsignedFromMessage(CirculoopMessage message) {
  return encodeUnsigned(
    type: message.type,
    ts: message.ts,
    fromId: message.fromId,
    toId: message.toId,
    body: message.body,
    flags: message.flags,
  );
}

/// Encodes the unsigned part of a frame.
Uint8List encodeUnsigned({
  required int type,
  required int ts,
  required List<int> fromId,
  required List<int> body,
  List<int>? toId,
  int flags = 0,
  int version = kProtocolVersion,
}) {
  if (version != kProtocolVersion) {
    throw CodecException('unsupported version $version');
  }
  if (!kMessageTypeNames.containsKey(type)) {
    throw CodecException('unknown message type 0x${type.toRadixString(16)}');
  }
  if (fromId.length != kActorIdBytes) {
    throw const CodecException('fromId must be 8 bytes');
  }
  if (body.length > kMaxBodyBytes) {
    throw CodecException('body over $kMaxBodyBytes bytes');
  }
  if (ts < 0 || ts > 0xFFFFFFFF) {
    throw const CodecException('ts out of u32 range');
  }
  if (flags & kFlagReserved != 0) {
    throw const CodecException('reserved flag bits set');
  }
  var effectiveFlags = flags & ~kFlagHasTo;
  if (toId != null) {
    if (toId.length != kActorIdBytes) {
      throw const CodecException('toId must be 8 bytes');
    }
    effectiveFlags |= kFlagHasTo;
  } else if (flags & kFlagHasTo != 0) {
    throw const CodecException('hasTo set without toId');
  }

  final builder = BytesBuilder(copy: false);
  builder.addByte(version);
  builder.addByte(type);
  builder.addByte(effectiveFlags);
  final tsBytes = Uint8List(4);
  ByteData.sublistView(tsBytes).setUint32(0, ts, Endian.big);
  builder.add(tsBytes);
  builder.add(fromId);
  if (toId != null) builder.add(toId);
  builder.addByte(body.length);
  builder.add(body);
  final out = builder.toBytes();
  if (out.length + kSignatureBytes > kMaxMessageBytes) {
    throw const CodecException('unsigned message too large to sign');
  }
  return out;
}

/// Encodes a message frame. When `signature` is given it is appended.
Uint8List encode(CirculoopMessage message) {
  final unsigned = encodeUnsignedFromMessage(message);
  final sig = message.signature;
  if (sig == null) return unsigned;
  if (sig.length != kSignatureBytes) {
    throw const CodecException('signature must be 64 raw bytes');
  }
  if (sig.every((b) => b == 0)) {
    throw const CodecException('signature must not be all zero');
  }
  if (unsigned.length + sig.length > kMaxMessageBytes) {
    throw const CodecException('message over $kMaxMessageBytes bytes');
  }
  final out = Uint8List(unsigned.length + sig.length);
  out.setAll(0, unsigned);
  out.setAll(unsigned.length, sig);
  return out;
}

/// Convenience top-level encoder matching the codec contract:
/// `encode(type, ts, fromId, body, toId: ..., signature: ...)`.
Uint8List encodeFrame({
  required int type,
  required int ts,
  required List<int> fromId,
  required List<int> body,
  List<int>? toId,
  int flags = 0,
  List<int>? signature,
}) {
  return encode(CirculoopMessage(
    type: type,
    ts: ts,
    fromId: fromId,
    body: body,
    toId: toId,
    flags: flags,
    signature: signature,
  ));
}

/// Decodes a frame. Structural errors throw [CodecException].
///
/// Signatures are length-checked (exactly 64 raw bytes) but cryptographic
/// verification is performed by [verify].
CirculoopMessage decode(List<int> bytes) {
  if (bytes.length > kMaxMessageBytes) {
    throw CodecException('message exceeds $kMaxMessageBytes bytes');
  }
  if (bytes.length < 16) {
    throw const CodecException('message too short');
  }
  final version = bytes[0];
  if (version != kProtocolVersion) {
    throw CodecException('unsupported version $version');
  }
  final type = bytes[1];
  if (!kMessageTypeNames.containsKey(type)) {
    throw CodecException('unknown message type 0x${type.toRadixString(16)}');
  }
  final flags = bytes[2];
  if (flags & kFlagReserved != 0) {
    throw const CodecException('reserved flag bits set');
  }
  final hasTo = (flags & kFlagHasTo) != 0;
  final headerLen = 15 + (hasTo ? kActorIdBytes : 0) + 1;
  if (bytes.length < headerLen) {
    throw const CodecException('truncated header');
  }
  final ts = ByteData.sublistView(Uint8List.fromList(bytes.sublist(3, 7)))
      .getUint32(0, Endian.big);
  final fromId = Uint8List.fromList(bytes.sublist(7, 15));
  Uint8List? toId;
  if (hasTo) {
    toId = Uint8List.fromList(bytes.sublist(15, 23));
  }
  final bodyLenOffset = 15 + (hasTo ? kActorIdBytes : 0);
  final bodyLen = bytes[bodyLenOffset];
  if (bodyLen > kMaxBodyBytes) {
    throw CodecException('bodyLen $bodyLen exceeds $kMaxBodyBytes');
  }
  final unsignedLen = headerLen + bodyLen;
  final Uint8List? signature;
  if (bytes.length == unsignedLen) {
    signature = null;
  } else if (bytes.length == unsignedLen + kSignatureBytes) {
    final sig = Uint8List.fromList(bytes.sublist(unsignedLen));
    if (sig.every((b) => b == 0)) {
      throw const CodecException('signature must not be all zero');
    }
    signature = sig;
  } else {
    throw CodecException(
      'length ${bytes.length} does not match bodyLen $bodyLen with or '
      'without a raw 64-byte signature',
    );
  }
  final body = Uint8List.fromList(bytes.sublist(headerLen, unsignedLen));
  return CirculoopMessage(
    version: version,
    type: type,
    flags: flags,
    ts: ts,
    fromId: fromId,
    toId: toId,
    body: body,
    signature: signature,
  );
}

/// `msgId` = first 12 bytes of SHA-256 over all bytes before the signature.
Uint8List messageIdFromUnsigned(List<int> unsignedBytes) {
  if (unsignedBytes.length > kMaxMessageBytes) {
    throw CodecException('unsigned message exceeds $kMaxMessageBytes bytes');
  }
  return Uint8List.fromList(sha256(unsignedBytes).sublist(0, kMsgIdBytes));
}

/// Accepts either a full signed/unsigned frame or raw unsigned bytes.
///
/// For a decodable frame the id is recomputed over the frame's unsigned prefix
/// (bytes before the signature); otherwise SHA-256 is taken over [bytes].
Uint8List msgId(List<int> bytes) {
  try {
    final message = decode(bytes);
    return message.id;
  } on CodecException {
    return Uint8List.fromList(sha256(bytes).sublist(0, kMsgIdBytes));
  }
}

/// Verifies `bytes` (a signed frame) against a compressed P-256 public key.
///
/// The key must hash to the frame's `fromId` and the 64-byte raw signature must
/// verify over the unsigned prefix.
bool verify(List<int> pubkeyCompressed, List<int> bytes) {
  try {
    final message = decode(bytes);
    final signature = message.signature;
    if (signature == null || signature.length != kSignatureBytes) return false;
    if (!bytesEqual(actorIdFromPublicKey(pubkeyCompressed), message.fromId)) {
      return false;
    }
    return verifyRawP256(
      pubkeyCompressed,
      message.unsignedBytes(),
      signature,
    );
  } on CodecException {
    return false;
  }
}

/// Signs a message with a 32-byte private scalar and returns the full signed
/// frame. `fromId` must equal the actor id derived from the key.
Uint8List signMessage({
  required CirculoopMessage message,
  required List<int> privateKey32,
}) {
  final pubkey = publicKeyFromPrivateKey(privateKey32);
  final derived = actorIdFromPublicKey(pubkey);
  if (!bytesEqual(derived, message.fromId)) {
    throw const CodecException('private key does not match fromId');
  }
  final unsigned = message.unsignedBytes();
  if (unsigned.length + kSignatureBytes > kMaxMessageBytes) {
    throw const CodecException('message over $kMaxMessageBytes bytes');
  }
  final signature = signRawP256(privateKey32, unsigned);
  return Uint8List.fromList([...unsigned, ...signature]);
}

// ------------------------------------------------------------- body helpers

int _u8(int value, String name) {
  if (value < 0 || value > 0xFF) {
    throw CodecException('$name out of u8 range');
  }
  return value;
}

int _u16(int value, String name) {
  if (value < 0 || value > 0xFFFF) {
    throw CodecException('$name out of u16 range');
  }
  return value;
}

int _u32(int value, String name) {
  if (value < 0 || value > 0xFFFFFFFF) {
    throw CodecException('$name out of u32 range');
  }
  return value;
}

Uint8List _pU8(int value, String name) => Uint8List.fromList([_u8(value, name)]);

Uint8List _pU16(int value, String name) {
  final out = Uint8List(2);
  ByteData.sublistView(out).setUint16(0, _u16(value, name), Endian.big);
  return out;
}

Uint8List _pU24(int value, String name) {
  if (value < 0 || value > 0xFFFFFF) {
    throw CodecException('$name out of u24 range');
  }
  return Uint8List.fromList([
    (value >> 16) & 0xFF,
    (value >> 8) & 0xFF,
    value & 0xFF,
  ]);
}

Uint8List _pU32(int value, String name) {
  final out = Uint8List(4);
  ByteData.sublistView(out).setUint32(0, _u32(value, name), Endian.big);
  return out;
}

Uint8List _pI32(int value, String name) {
  if (value < -0x80000000 || value > 0x7FFFFFFF) {
    throw CodecException('$name out of i32 range');
  }
  final out = Uint8List(4);
  ByteData.sublistView(out).setInt32(0, value, Endian.big);
  return out;
}

Uint8List _pBytes(List<int> value, int length, String name) {
  if (value.length != length) {
    throw CodecException('$name must be $length bytes');
  }
  return Uint8List.fromList(value);
}

Uint8List _pUtf8(String value, int maxLen, String name) {
  final encoded = utf8.encode(value);
  if (encoded.isEmpty || encoded.length > maxLen) {
    throw CodecException('$name must be 1..$maxLen UTF-8 bytes');
  }
  return Uint8List.fromList(encoded);
}

Uint8List _join(List<List<int>> parts) {
  final builder = BytesBuilder(copy: false);
  for (final part in parts) {
    builder.add(part);
  }
  return builder.toBytes();
}

// -------------------------------------------------------------- body builders

Uint8List announceBody(List<int> pubkeyCompressed, int caps, String nick) {
  final nickBytes = _pUtf8(nick, 20, 'nick');
  return _join([
    _pBytes(pubkeyCompressed, 33, 'pubkey'),
    _pU8(caps, 'caps'),
    _pU8(nickBytes.length, 'nickLen'),
    nickBytes,
  ]);
}

Uint8List listingBody({
  required int crop,
  required int qtyKg,
  required int askPaise,
  required int region,
  required int validUntil,
  required int grade,
  List<int>? batchId,
}) {
  return _join([
    _pU8(crop, 'crop'),
    _pU32(qtyKg, 'qtyKg'),
    _pU32(askPaise, 'askPaise'),
    _pU8(region, 'region'),
    _pU32(validUntil, 'validUntil'),
    _pU8(grade, 'grade'),
    _pBytes(batchId ?? List<int>.filled(kMsgIdBytes, 0), kMsgIdBytes, 'batchId'),
  ]);
}

Uint8List orderBody({
  required List<int> listingId,
  required int qtyKg,
  required int bidPaise,
  required int validUntil,
}) {
  return _join([
    _pBytes(listingId, kMsgIdBytes, 'listingId'),
    _pU32(qtyKg, 'qtyKg'),
    _pU32(bidPaise, 'bidPaise'),
    _pU32(validUntil, 'validUntil'),
  ]);
}

Uint8List orderIdBody(List<int> orderId) =>
    _pBytes(orderId, kMsgIdBytes, 'orderId');
Uint8List barterAcceptBody(List<int> offerId) =>
    _pBytes(offerId, kMsgIdBytes, 'offerId');

Uint8List barterOfferBody({
  required int giveCrop,
  required int giveKg,
  required int wantCrop,
  required int wantKg,
  required int region,
  required int validUntil,
}) {
  return _join([
    _pU8(giveCrop, 'giveCrop'),
    _pU32(giveKg, 'giveKg'),
    _pU8(wantCrop, 'wantCrop'),
    _pU32(wantKg, 'wantKg'),
    _pU8(region, 'region'),
    _pU32(validUntil, 'validUntil'),
  ]);
}

Uint8List tamperAlertBody({
  required List<int> batchId,
  required int kind,
  required int latMicro,
  required int lonMicro,
  required int detectedTs,
}) {
  return _join([
    _pBytes(batchId, kMsgIdBytes, 'batchId'),
    _pU8(kind, 'kind'),
    _pI32(latMicro, 'lat'),
    _pI32(lonMicro, 'lon'),
    _pU32(detectedTs, 'detectedTs'),
  ]);
}

Uint8List batchRegisterBody({
  required int crop,
  required int weightKg,
  required int harvestTs,
  required int region,
  required int grade,
}) {
  return _join([
    _pU8(crop, 'crop'),
    _pU32(weightKg, 'weightKg'),
    _pU32(harvestTs, 'harvestTs'),
    _pU8(region, 'region'),
    _pU8(grade, 'grade'),
  ]);
}

Uint8List bindBody(List<int> batchId, List<int> boxId) {
  return _join([
    _pBytes(batchId, kMsgIdBytes, 'batchId'),
    _pBytes(boxId, kActorIdBytes, 'boxId'),
  ]);
}

Uint8List priceTableBody({
  required int region,
  required int version,
  required int asOf,
  required int part,
  required int parts,
  required List<({int crop, int pricePaise, int trades})> rows,
}) {
  if (rows.isEmpty || rows.length > 19) {
    throw const CodecException('price table needs 1..19 rows');
  }
  if (part < 1 || part > parts || parts > 0xFF) {
    throw const CodecException('bad part/parts');
  }
  return _join([
    _pU8(region, 'region'),
    _pU32(version, 'version'),
    _pU32(asOf, 'asOf'),
    _pU8(part, 'part'),
    _pU8(parts, 'parts'),
    _pU8(rows.length, 'n'),
    for (final row in rows)
      _join([
        _pU8(row.crop, 'crop'),
        _pU24(row.pricePaise, 'pricePaise'),
        _pU8(row.trades, 'trades'),
      ]),
  ]);
}

Uint8List priceBeaconBody({
  required int region,
  required int version,
  required List<int> hash8,
}) {
  return _join([
    _pU8(region, 'region'),
    _pU32(version, 'version'),
    _pBytes(hash8, 8, 'hash8'),
  ]);
}

Uint8List receiptBody({
  required List<int> msgId,
  required int status,
  required int reason,
  required int seq,
  required List<int> head8,
}) {
  return _join([
    _pBytes(msgId, kMsgIdBytes, 'msgId'),
    _pU8(status, 'status'),
    _pU8(reason, 'reason'),
    _pU32(seq, 'seq'),
    _pBytes(head8, 8, 'head8'),
  ]);
}

Uint8List noticeBody({
  required int kind,
  required List<int> refId,
  required int seq,
  required int qtyG,
  required int detail,
}) {
  return _join([
    _pU8(kind, 'kind'),
    _pBytes(refId, kMsgIdBytes, 'refId'),
    _pU32(seq, 'seq'),
    _pU32(qtyG, 'qtyG'),
    _pU32(detail, 'detail'),
  ]);
}

Uint8List checkpointBody({
  required int seq,
  required int fromSeq,
  required List<int> merkleRoot,
  required List<int> headHash,
  required int issuedAt,
}) {
  return _join([
    _pU32(seq, 'seq'),
    _pU32(fromSeq, 'fromSeq'),
    _pBytes(merkleRoot, 32, 'merkleRoot'),
    _pBytes(headHash, 32, 'headHash'),
    _pU32(issuedAt, 'issuedAt'),
  ]);
}

// CircuLoop lot message bodies.

Uint8List lotCreateBody({
  required int material,
  required int condition,
  required int grade,
  required int contaminationBps,
  required int weightG,
}) {
  return _join([
    _pU8(material, 'material'),
    _pU8(condition, 'condition'),
    _pU8(grade, 'grade'),
    _pU16(contaminationBps, 'contaminationBps'),
    _pU32(weightG, 'weightG'),
  ]);
}

Uint8List lotHandoverBody(List<int> lotId) =>
    _pBytes(lotId, kLotIdBytes, 'lotId');

Uint8List lotReceiveBody(List<int> lotId) =>
    _pBytes(lotId, kLotIdBytes, 'lotId');

Uint8List lotSplitBody({
  required List<int> parentLotId,
  required List<int> childWeightsG,
}) {
  if (childWeightsG.length < 2 || childWeightsG.length > 16) {
    throw const CodecException('split needs 2..16 child weights');
  }
  return _join([
    _pBytes(parentLotId, kLotIdBytes, 'parentLotId'),
    _pU8(childWeightsG.length, 'count'),
    for (var i = 0; i < childWeightsG.length; i++)
      _pU32(childWeightsG[i], 'childWeightsG[$i]'),
  ]);
}

Uint8List lotMergeBody({
  required int outputWeightG,
  required List<List<int>> inputLotIds,
}) {
  if (inputLotIds.length < 2 || inputLotIds.length > 8) {
    throw const CodecException('merge needs 2..8 input lots');
  }
  return _join([
    _pU32(outputWeightG, 'outputWeightG'),
    _pU8(inputLotIds.length, 'count'),
    for (var i = 0; i < inputLotIds.length; i++)
      _pBytes(inputLotIds[i], kLotIdBytes, 'inputLotIds[$i]'),
  ]);
}

Uint8List lotProcessBody({
  required int process,
  required List<int> inputLotId,
  required List<LotProcessOutput> outputs,
}) {
  if (outputs.isEmpty || outputs.length > 8) {
    throw const CodecException('process needs 1..8 outputs');
  }
  return _join([
    _pU8(process, 'process'),
    _pBytes(inputLotId, kLotIdBytes, 'inputLotId'),
    _pU8(outputs.length, 'count'),
    for (final output in outputs) ...[
      _pU8(output.material, 'output.material'),
      _pU8(output.grade, 'output.grade'),
      _pU16(output.contaminationBps, 'output.contaminationBps'),
      _pU32(output.weightG, 'output.weightG'),
    ],
  ]);
}

/// One output specification inside a LOT_PROCESS body.
class LotProcessOutput {
  final int material;
  final int grade;
  final int contaminationBps;
  final int weightG;

  const LotProcessOutput({
    required this.material,
    required this.grade,
    required this.contaminationBps,
    required this.weightG,
  });

  Map<String, dynamic> toJson() => {
        'material': material,
        'grade': grade,
        'contaminationBps': contaminationBps,
        'weightG': weightG,
      };
}

// --------------------------------------------------------------- body parsing

class _Reader {
  final Uint8List _bytes;
  int offset = 0;
  _Reader(this._bytes);

  int get remaining => _bytes.length - offset;

  Uint8List take(int n, String name) {
    if (n < 0 || offset + n > _bytes.length) {
      throw CodecException('truncated $name');
    }
    final out = Uint8List.fromList(_bytes.sublist(offset, offset + n));
    offset += n;
    return out;
  }

  int u8(String name) => take(1, name)[0];

  int u16(String name) {
    final b = take(2, name);
    return (b[0] << 8) | b[1];
  }

  int u24(String name) {
    final b = take(3, name);
    return (b[0] << 16) | (b[1] << 8) | b[2];
  }

  int u32(String name) {
    final b = take(4, name);
    return ByteData.sublistView(b).getUint32(0, Endian.big);
  }

  int i32(String name) {
    final b = take(4, name);
    return ByteData.sublistView(b).getInt32(0, Endian.big);
  }

  void expectEnd(int type) {
    if (offset != _bytes.length) {
      throw CodecException(
        'trailing $remaining bytes in ${messageTypeName(type)} body',
      );
    }
  }
}

/// Decodes a type-specific body into a typed map. Throws [CodecException] on
/// structural errors (wrong length, impossible counts, malformed UTF-8).
Map<String, dynamic> decodeBody(int type, List<int> bodyBytes) {
  if (bodyBytes.length > kMaxBodyBytes) {
    throw const CodecException('body too large');
  }
  if (!kMessageTypeNames.containsKey(type)) {
    throw CodecException('unknown message type 0x${type.toRadixString(16)}');
  }
  final r = _Reader(Uint8List.fromList(bodyBytes));
  final Map<String, dynamic> out = {};
  switch (type) {
    case kTypeAnnounce:
      out['pubkey'] = r.take(33, 'pubkey');
      out['caps'] = r.u8('caps');
      final nickLen = r.u8('nickLen');
      if (nickLen < 1 || nickLen > 20) {
        throw const CodecException('bad nickLen');
      }
      out['nick'] = utf8.decode(r.take(nickLen, 'nick'), allowMalformed: false);
      break;
    case kTypeListing:
      out['crop'] = r.u8('crop');
      out['qtyKg'] = r.u32('qtyKg');
      out['askPaise'] = r.u32('askPaise');
      out['region'] = r.u8('region');
      out['validUntil'] = r.u32('validUntil');
      out['grade'] = r.u8('grade');
      out['batchId'] = r.take(kMsgIdBytes, 'batchId');
      break;
    case kTypeOrder:
      out['listingId'] = r.take(kMsgIdBytes, 'listingId');
      out['qtyKg'] = r.u32('qtyKg');
      out['bidPaise'] = r.u32('bidPaise');
      out['validUntil'] = r.u32('validUntil');
      break;
    case kTypeOrderAccept:
    case kTypeOrderCancel:
    case kTypeDelivered:
      out['orderId'] = r.take(kMsgIdBytes, 'orderId');
      break;
    case kTypeBarterOffer:
      out['giveCrop'] = r.u8('giveCrop');
      out['giveKg'] = r.u32('giveKg');
      out['wantCrop'] = r.u8('wantCrop');
      out['wantKg'] = r.u32('wantKg');
      out['region'] = r.u8('region');
      out['validUntil'] = r.u32('validUntil');
      break;
    case kTypeBarterAccept:
      out['offerId'] = r.take(kMsgIdBytes, 'offerId');
      break;
    case kTypeTamperAlert:
      out['batchId'] = r.take(kMsgIdBytes, 'batchId');
      out['kind'] = r.u8('kind');
      out['latMicro'] = r.i32('lat');
      out['lonMicro'] = r.i32('lon');
      out['detectedTs'] = r.u32('detectedTs');
      break;
    case kTypeBatchRegister:
      out['crop'] = r.u8('crop');
      out['weightKg'] = r.u32('weightKg');
      out['harvestTs'] = r.u32('harvestTs');
      out['region'] = r.u8('region');
      out['grade'] = r.u8('grade');
      break;
    case kTypeBind:
      out['batchId'] = r.take(kMsgIdBytes, 'batchId');
      out['boxId'] = r.take(kActorIdBytes, 'boxId');
      break;
    case kTypePriceTable:
      out['region'] = r.u8('region');
      out['version'] = r.u32('version');
      out['asOf'] = r.u32('asOf');
      out['part'] = r.u8('part');
      out['parts'] = r.u8('parts');
      final n = r.u8('n');
      if (n < 1 || n > 19) {
        throw const CodecException('bad table row count');
      }
      final rows = <Map<String, int>>[];
      for (var i = 0; i < n; i++) {
        rows.add({
          'crop': r.u8('crop'),
          'pricePaise': r.u24('pricePaise'),
          'trades': r.u8('trades'),
        });
      }
      out['rows'] = rows;
      break;
    case kTypePriceBeacon:
      out['region'] = r.u8('region');
      out['version'] = r.u32('version');
      out['hash8'] = r.take(8, 'hash8');
      break;
    case kTypeReceipt:
      out['msgId'] = r.take(kMsgIdBytes, 'msgId');
      out['status'] = r.u8('status');
      out['reason'] = r.u8('reason');
      out['seq'] = r.u32('seq');
      out['head8'] = r.take(8, 'head8');
      break;
    case kTypeNotice:
      out['kind'] = r.u8('kind');
      out['refId'] = r.take(kMsgIdBytes, 'refId');
      out['seq'] = r.u32('seq');
      out['qtyG'] = r.u32('qtyG');
      out['detail'] = r.u32('detail');
      break;
    case kTypeCheckpoint:
      out['seq'] = r.u32('seq');
      out['fromSeq'] = r.u32('fromSeq');
      out['merkleRoot'] = r.take(32, 'merkleRoot');
      out['headHash'] = r.take(32, 'headHash');
      out['issuedAt'] = r.u32('issuedAt');
      break;
    case kTypeLotCreate:
      out['material'] = r.u8('material');
      out['condition'] = r.u8('condition');
      out['grade'] = r.u8('grade');
      out['contaminationBps'] = r.u16('contaminationBps');
      out['weightG'] = r.u32('weightG');
      break;
    case kTypeLotHandover:
      out['lotId'] = r.take(kLotIdBytes, 'lotId');
      break;
    case kTypeLotReceive:
      out['lotId'] = r.take(kLotIdBytes, 'lotId');
      break;
    case kTypeLotSplit:
      out['parentLotId'] = r.take(kLotIdBytes, 'parentLotId');
      final count = r.u8('count');
      if (count < 2 || count > 16) {
        throw const CodecException('bad split count');
      }
      out['childWeightsG'] = [for (var i = 0; i < count; i++) r.u32('weight')];
      break;
    case kTypeLotMerge:
      out['outputWeightG'] = r.u32('outputWeightG');
      final count = r.u8('count');
      if (count < 2 || count > 8) {
        throw const CodecException('bad merge count');
      }
      out['inputLotIds'] = [
        for (var i = 0; i < count; i++) r.take(kLotIdBytes, 'inputLotId'),
      ];
      break;
    case kTypeLotProcess:
      out['process'] = r.u8('process');
      out['inputLotId'] = r.take(kLotIdBytes, 'inputLotId');
      final count = r.u8('count');
      if (count < 1 || count > 8) {
        throw const CodecException('bad process output count');
      }
      out['outputs'] = [
        for (var i = 0; i < count; i++)
          {
            'material': r.u8('material'),
            'grade': r.u8('grade'),
            'contaminationBps': r.u16('contaminationBps'),
            'weightG': r.u32('weightG'),
          },
      ];
      break;
    default:
      throw CodecException('unhandled message type 0x${type.toRadixString(16)}');
  }
  r.expectEnd(type);
  return out;
}
