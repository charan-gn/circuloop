import 'dart:convert';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

/// Ledger signing identity derived from the `ledgerSigningKey` password.
///
/// The key is a 32-byte big-endian P-256 private scalar encoded as 64 hex
/// characters in `config/passwords.yaml` under the active run mode (or under
/// the `shared` section).
class LedgerKeys {
  final Uint8List privateKey32;
  final Uint8List pubkey;
  final Uint8List actorId;

  LedgerKeys._(this.privateKey32, this.pubkey, this.actorId);

  factory LedgerKeys.fromPrivateKeyHex(String hex) {
    final Uint8List privateKey;
    try {
      privateKey = hexDecode(hex);
    } on FormatException catch (e) {
      throw StateError('ledgerSigningKey is not valid hex: ${e.message}');
    }
    if (privateKey.length != 32) {
      throw StateError('ledgerSigningKey must be 32 bytes (64 hex chars)');
    }
    final pubkey = publicKeyFromPrivateKey(privateKey);
    return LedgerKeys._(privateKey, pubkey, actorIdFromPublicKey(pubkey));
  }

  factory LedgerKeys.fromSession(Session session) {
    final hex = session.passwords['ledgerSigningKey'];
    if (hex == null || hex.isEmpty) {
      throw StateError(
        'Missing `ledgerSigningKey` in config/passwords.yaml for run mode '
        '"${session.server.runMode}"',
      );
    }
    return LedgerKeys.fromPrivateKeyHex(hex);
  }
}

/// ASCII bytes helper.
Uint8List asciiBytes(String text) => Uint8List.fromList(ascii.encode(text));

/// P-256 seed for the hash chain before the first ledger entry.
final Uint8List kGenesisHash = sha256(asciiBytes('circuloop.genesis.v1'));

/// The zero actor id, used for frames whose sender cannot be extracted.
final Uint8List kZeroActorId = Uint8List(kActorIdBytes);

/// `entryHash = SHA-256("circuloop.entry.v1" || prevHash(32) || msgId(12) ||
/// type(1) || seq_u32be(4))`.
///
/// The hash commits to ordering and the message only. Application status
/// (accepted / rejected / pending) is intentionally excluded so a pending
/// entry can later resolve without rewriting history.
Uint8List computeEntryHash({
  required List<int> prevHash,
  required List<int> msgIdBytes,
  required int type,
  required int seq,
}) {
  if (prevHash.length != 32) {
    throw ArgumentError('prevHash must be 32 bytes');
  }
  if (msgIdBytes.length != kMsgIdBytes) {
    throw ArgumentError('msgId must be $kMsgIdBytes bytes');
  }
  if (seq < 0 || seq > 0xFFFFFFFF) {
    throw ArgumentError('seq out of u32 range');
  }
  final builder = BytesBuilder(copy: false);
  builder.add(asciiBytes('circuloop.entry.v1'));
  builder.add(prevHash);
  builder.add(msgIdBytes);
  builder.addByte(type & 0xFF);
  final seqBytes = Uint8List(4);
  ByteData.sublistView(seqBytes).setUint32(0, seq, Endian.big);
  builder.add(seqBytes);
  return sha256(builder.toBytes());
}

/// Deterministic child lot id:
/// `SHA-256("circuloop.lot.<domain>.v1" || msgId(12) || index_u8)[0..12]`.
///
/// [domain] is `split`, `merge` or `process`.
Uint8List deriveChildLotId({
  required String domain,
  required List<int> msgIdBytes,
  required int index,
}) {
  if (domain != 'split' && domain != 'merge' && domain != 'process') {
    throw ArgumentError('unknown lot domain $domain');
  }
  if (msgIdBytes.length != kMsgIdBytes) {
    throw ArgumentError('msgId must be $kMsgIdBytes bytes');
  }
  if (index < 0 || index > 0xFF) {
    throw ArgumentError('child index out of u8 range');
  }
  return sha256([
    ...asciiBytes('circuloop.lot.$domain.v1'),
    ...msgIdBytes,
    index,
  ]).sublist(0, kLotIdBytes);
}

/// Merkle root over ledger entry hashes.
///
/// * leaf = `SHA-256("circuloop.leaf.v1" || entryHash(32))`
/// * node = `SHA-256("circuloop.node.v1" || left(32) || right(32))`
/// * an odd trailing node is paired with itself at each level.
Uint8List computeMerkleRoot(List<Uint8List> entryHashes) {
  if (entryHashes.isEmpty) {
    throw ArgumentError('cannot build a Merkle root over zero entries');
  }
  var level = <Uint8List>[
    for (final hash in entryHashes)
      sha256([...asciiBytes('circuloop.leaf.v1'), ...hash]),
  ];
  while (level.length > 1) {
    final next = <Uint8List>[];
    for (var i = 0; i < level.length; i += 2) {
      final left = level[i];
      final right = i + 1 < level.length ? level[i + 1] : left;
      next.add(sha256([...asciiBytes('circuloop.node.v1'), ...left, ...right]));
    }
    level = next;
  }
  return level.first;
}

/// Current Unix time in seconds (fits the u32 `ts` field until 2106).
int nowSeconds() => DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;

/// Signs a ledger-originated frame (RECEIPT, NOTICE or CHECKPOINT).
///
/// Ledger frames always have the `ledgerSigned` flag and always carry a
/// `toId` (the zero actor id when there is no meaningful recipient).
Uint8List signLedgerFrame(
  LedgerKeys keys, {
  required int type,
  required List<int> body,
  required List<int> toId,
  int? ts,
}) {
  final message = CirculoopMessage(
    type: type,
    ts: ts ?? nowSeconds(),
    fromId: keys.actorId,
    toId: toId,
    body: body,
    flags: kFlagLedgerSigned,
  );
  return signMessage(message: message, privateKey32: keys.privateKey32);
}

Uint8List buildReceiptFrame(
  LedgerKeys keys, {
  required List<int> msgId,
  required int status,
  required int reason,
  required int seq,
  required List<int> head8,
  required List<int> recipientActorId,
}) {
  return signLedgerFrame(
    keys,
    type: kTypeReceipt,
    toId: recipientActorId,
    body: receiptBody(
      msgId: msgId,
      status: status,
      reason: reason,
      seq: seq,
      head8: head8,
    ),
  );
}

Uint8List buildNoticeFrame(
  LedgerKeys keys, {
  required int kind,
  required List<int> refId,
  required int seq,
  required int qtyG,
  required int detail,
  required List<int> recipientActorId,
}) {
  return signLedgerFrame(
    keys,
    type: kTypeNotice,
    toId: recipientActorId,
    body: noticeBody(
      kind: kind,
      refId: refId,
      seq: seq,
      qtyG: qtyG,
      detail: detail,
    ),
  );
}

Uint8List buildCheckpointFrame(
  LedgerKeys keys, {
  required int seq,
  required int fromSeq,
  required List<int> merkleRoot,
  required List<int> headHash,
  required int issuedAt,
}) {
  return signLedgerFrame(
    keys,
    type: kTypeCheckpoint,
    toId: kZeroActorId,
    body: checkpointBody(
      seq: seq,
      fromSeq: fromSeq,
      merkleRoot: merkleRoot,
      headHash: headHash,
      issuedAt: issuedAt,
    ),
  );
}

/// Best-effort extraction of the type / sender from raw frame bytes that may
/// not decode, used to address rejection receipts.
({int type, Uint8List fromId}) sniffFrameHeader(List<int> bytes) {
  final type = bytes.length >= 2 ? bytes[1] : 0;
  final fromId = bytes.length >= 15
      ? Uint8List.fromList(bytes.sublist(7, 15))
      : Uint8List(kActorIdBytes);
  return (type: type, fromId: fromId);
}

/// Converts a `DateTime`/timestamp value read from raw SQL into `DateTime`.
DateTime parseDbDateTime(Object? value) {
  if (value is DateTime) return value;
  if (value is String) return DateTime.parse(value);
  throw StateError('unexpected timestamp value: $value');
}

/// Parses a json/jsonb column that may arrive as String or as an already
/// decoded List/Map.
Object? parseDbJson(Object? value) {
  if (value == null) return null;
  if (value is String) {
    if (value.isEmpty) return null;
    return jsonDecode(value);
  }
  return value;
}

List<String>? parseDbStringList(Object? value) {
  final decoded = parseDbJson(value);
  if (decoded == null) return null;
  if (decoded is List) return decoded.map((e) => e.toString()).toList();
  throw StateError('unexpected json column value: $value');
}

/// Normalizes the supported integer types from raw SQL rows.
int asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is BigInt) return value.toInt();
  if (value is String) return int.parse(value);
  throw StateError('unexpected integer value: $value');
}

int? asIntOrNull(Object? value) => value == null ? null : asInt(value);

String asString(Object? value) {
  if (value is String) return value;
  throw StateError('unexpected text value: $value');
}

/// Converts a Serverpod `ByteData` endpoint argument to bytes.
Uint8List bytesOf(ByteData data) => data.buffer
    .asUint8List(data.offsetInBytes, data.lengthInBytes);

/// Wraps bytes for returning a `ByteData` endpoint result.
ByteData byteDataOf(List<int> bytes) =>
    ByteData.sublistView(Uint8List.fromList(bytes));
