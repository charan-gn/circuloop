import 'dart:convert';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'ledger_crypto.dart';

/// Transaction-scoped database helpers for the sequencer.
class LedgerCtx {
  final Session session;
  final Transaction tx;

  LedgerCtx(this.session, this.tx);

  Future<List<Map<String, dynamic>>> select(
    String sql, [
    Map<String, Object?> params = const {},
  ]) async {
    final result = await session.db.unsafeQuery(
      sql,
      transaction: tx,
      parameters: params.isEmpty ? null : QueryParameters.named(params),
    );
    return [for (final row in result) row.toColumnMap()];
  }

  Future<int> execute(
    String sql, [
    Map<String, Object?> params = const {},
  ]) {
    return session.db.unsafeExecute(
      sql,
      transaction: tx,
      parameters: params.isEmpty ? null : QueryParameters.named(params),
    );
  }
}

/// Runs a read outside any explicit transaction.
Future<List<Map<String, dynamic>>> selectNoTx(
  Session session,
  String sql, [
  Map<String, Object?> params = const {},
]) async {
  final result = await session.db.unsafeQuery(
    sql,
    parameters: params.isEmpty ? null : QueryParameters.named(params),
  );
  return [for (final row in result) row.toColumnMap()];
}

/// Runs a write outside any explicit transaction.
Future<int> executeNoTx(
  Session session,
  String sql, [
  Map<String, Object?> params = const {},
]) {
  return session.db.unsafeExecute(
    sql,
    parameters: params.isEmpty ? null : QueryParameters.named(params),
  );
}

Map<String, dynamic>? firstRow(List<Map<String, dynamic>> rows) =>
    rows.isEmpty ? null : rows.first;

// ------------------------------------------------------------ plan effects

/// A side effect produced by an accepted lot message.
sealed class LedgerEffect {
  const LedgerEffect();
}

class InsertLotEffect extends LedgerEffect {
  final String lotId;
  final int material;
  final int condition;
  final int grade;
  final int contaminationBps;
  final int weightG;
  final String ownerId;
  final String status;
  final String originMsgId;

  const InsertLotEffect({
    required this.lotId,
    required this.material,
    required this.condition,
    required this.grade,
    required this.contaminationBps,
    required this.weightG,
    required this.ownerId,
    required this.status,
    required this.originMsgId,
  });
}

class UpdateLotEffect extends LedgerEffect {
  final String lotId;
  final String? status;
  final String? ownerId;
  final String? pendingReceiverId;
  final bool clearPendingReceiver;
  final String? pendingSenderId;
  final bool clearPendingSender;

  const UpdateLotEffect(
    this.lotId, {
    this.status,
    this.ownerId,
    this.pendingReceiverId,
    this.clearPendingReceiver = false,
    this.pendingSenderId,
    this.clearPendingSender = false,
  });
}

class InsertEventEffect extends LedgerEffect {
  final String lotId;
  final String eventType;
  final String actorId;
  final int seq;
  final String msgId;
  final List<String>? parentLotIds;
  final List<String>? childLotIds;
  final int weightG;

  const InsertEventEffect({
    required this.lotId,
    required this.eventType,
    required this.actorId,
    required this.seq,
    required this.msgId,
    this.parentLotIds,
    this.childLotIds,
    required this.weightG,
  });
}

class NoticeEffect extends LedgerEffect {
  final int kind;
  final Uint8List refId;
  final int qtyG;
  final int detail;
  final String toActorId;

  const NoticeEffect({
    required this.kind,
    required this.refId,
    required this.qtyG,
    required this.detail,
    required this.toActorId,
  });
}

// ---------------------------------------------------------------- verdicts

sealed class LedgerVerdict {
  const LedgerVerdict();
}

/// Message is valid and should be applied as [effects].
class AcceptedVerdict extends LedgerVerdict {
  final List<LedgerEffect> effects;

  /// Lot ids created or modified by [effects].
  final Set<String> touchedLotIds;

  const AcceptedVerdict(this.effects, this.touchedLotIds);
}

/// Message is semantically invalid; [reason] is a `kReason*` code.
class RejectedVerdict extends LedgerVerdict {
  final int reason;
  final int qtyG;

  const RejectedVerdict(this.reason, {this.qtyG = 0});
}

/// Message depends on [missingDependency] (a 12-byte lot id in hex).
class PendingVerdict extends LedgerVerdict {
  final String missingDependency;
  final int qtyG;

  const PendingVerdict(this.missingDependency, {this.qtyG = 0});
}

// ------------------------------------------------------------- row mappers

Receipt receiptFromRow(Map<String, dynamic> r) => Receipt(
      id: asIntOrNull(r['id']),
      msgId: asString(r['msgId']),
      status: asInt(r['status']),
      reason: asInt(r['reason']),
      seq: asInt(r['seq']),
      head8: asString(r['head8']),
      type: asInt(r['type']),
      actorId: asString(r['actorId']),
      signedBytes: asString(r['signedBytes']),
      updatedAt: parseDbDateTime(r['updatedAt']),
    );

LedgerEntry ledgerEntryFromRow(Map<String, dynamic> r) => LedgerEntry(
      id: asIntOrNull(r['id']),
      seq: asInt(r['seq']),
      msgId: asString(r['msgId']),
      type: asInt(r['type']),
      actorId: asString(r['actorId']),
      bytes: asString(r['bytes']),
      receivedAt: parseDbDateTime(r['receivedAt']),
      status: asString(r['status']),
      statusCode: asInt(r['statusCode']),
      reasonCode: asInt(r['reasonCode']),
      ledgerHash: asString(r['ledgerHash']),
    );

Lot lotFromRow(Map<String, dynamic> r) => Lot(
      id: asIntOrNull(r['id']),
      lotId: asString(r['lotId']),
      material: asInt(r['material']),
      condition: asInt(r['condition']),
      grade: asInt(r['grade']),
      contaminationBps: asInt(r['contaminationBps']),
      weightG: asInt(r['weightG']),
      ownerId: asString(r['ownerId']),
      status: asString(r['status']),
      pendingReceiverId: r['pendingReceiverId'] == null
          ? null
          : asString(r['pendingReceiverId']),
      pendingSenderId:
          r['pendingSenderId'] == null ? null : asString(r['pendingSenderId']),
      originMsgId: asString(r['originMsgId']),
      createdAt: parseDbDateTime(r['createdAt']),
      updatedAt: parseDbDateTime(r['updatedAt']),
    );

LotEvent lotEventFromRow(Map<String, dynamic> r) => LotEvent(
      id: asIntOrNull(r['id']),
      lotId: asString(r['lotId']),
      eventType: asString(r['eventType']),
      actorId: asString(r['actorId']),
      seq: asInt(r['seq']),
      msgId: asString(r['msgId']),
      parentLotIds: parseDbStringList(r['parentLotIds']),
      childLotIds: parseDbStringList(r['childLotIds']),
      weightG: asInt(r['weightG']),
      createdAt: parseDbDateTime(r['createdAt']),
    );

Notice noticeFromRow(Map<String, dynamic> r) => Notice(
      id: asIntOrNull(r['id']),
      kind: asInt(r['kind']),
      refId: asString(r['refId']),
      seq: asInt(r['seq']),
      qtyG: asInt(r['qtyG']),
      detail: asInt(r['detail']),
      toActorId: asString(r['toActorId']),
      fromActorId: asString(r['fromActorId']),
      signedBytes: asString(r['signedBytes']),
      createdAt: parseDbDateTime(r['createdAt']),
    );

Actor actorFromRow(Map<String, dynamic> r) => Actor(
      id: asIntOrNull(r['id']),
      actorId: asString(r['actorId']),
      pubkey: asString(r['pubkey']),
      role: asString(r['role']),
      status: r['status'] == null ? null : asString(r['status']),
      registeredAt: parseDbDateTime(r['registeredAt']),
    );

Checkpoint checkpointFromRow(Map<String, dynamic> r) => Checkpoint(
      id: asIntOrNull(r['id']),
      seq: asInt(r['seq']),
      fromSeq: asInt(r['fromSeq']),
      merkleRoot: asString(r['merkleRoot']),
      headHash: asString(r['headHash']),
      signedBytes: asString(r['signedBytes']),
      createdAt: parseDbDateTime(r['createdAt']),
    );

/// JSON-encodes an optional list of lot ids for a `json` column parameter.
String? encodeJsonList(List<String>? values) =>
    values == null ? null : jsonEncode(values);
