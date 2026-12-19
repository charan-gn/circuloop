import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'domain.dart';
import 'mappers.dart';

class LedgerQueryService {
  static Future<ReceiptView?> getReceipt(
    Session session,
    String msgId,
  ) async {
    final row = await dbQueryOne(
      session,
      'SELECT * FROM receipt WHERE msg_id = @msgId',
      params: {'msgId': msgId},
    );
    return row == null ? null : receiptViewFromRow(row);
  }

  static Future<LedgerSyncView> syncSince(
    Session session, {
    required int seq,
    int? limit,
  }) async {
    final take = normalizeLimit(limit ?? 0, defaultValue: 100, max: 500);
    final fromSeq = seq < 0 ? 0 : seq;
    final rows = await dbQuery(
      session,
      'SELECT * FROM ledger_entry WHERE seq > @seq ORDER BY seq ASC '
      'LIMIT @limit',
      params: {'seq': fromSeq, 'limit': take + 1},
    );
    final hasMore = rows.length > take;
    final selected = hasMore ? rows.sublist(0, take) : rows;
    final entries = selected.map(ledgerEntryViewFromRow).toList();
    final nextSeq = entries.isEmpty ? fromSeq : entries.last.seq;
    final headRow = await dbQueryOne(
      session,
      'SELECT seq FROM ledger_head WHERE id = 1',
    );
    final headSeq = headRow == null ? 0 : asInt(headRow['seq']);
    final checkpoint = await latestCheckpoint(session);
    return LedgerSyncView(
      entries: entries,
      fromSeq: fromSeq,
      nextSeq: nextSeq,
      headSeq: headSeq,
      hasMore: hasMore,
      checkpoint: checkpoint,
    );
  }

  static Future<int> headSeq(Session session) async {
    final row = await dbQueryOne(
      session,
      'SELECT seq FROM ledger_head WHERE id = 1',
    );
    return row == null ? 0 : asInt(row['seq']);
  }

  static Future<CheckpointView?> latestCheckpoint(Session session) async {
    final row = await dbQueryOne(
      session,
      'SELECT * FROM checkpoint ORDER BY seq DESC LIMIT 1',
    );
    return row == null ? null : checkpointViewFromRow(row);
  }

  static Future<List<NoticeView>> noticesForActor(
    Session session,
    String actorId, {
    int? limit,
  }) async {
    final take = normalizeLimit(limit ?? 0, defaultValue: 500, max: 1000);
    final rows = await dbQuery(
      session,
      'SELECT * FROM notice WHERE actor_id = @actorId '
      'ORDER BY seq ASC, created_at ASC, notice_id ASC LIMIT @limit',
      params: {'actorId': actorId, 'limit': take},
    );
    return rows.map(noticeViewFromRow).toList();
  }
}
