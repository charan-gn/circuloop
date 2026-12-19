import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'domain.dart';
import 'mappers.dart';

class ReputationService {
  static int computeScore({
    required int completedOrders,
    required int disputesWon,
    required int disputesPartial,
    required int disputesLost,
    required int canceledOrders,
  }) {
    return clampInt(
      reputationBase +
          10 * completedOrders +
          20 * disputesWon +
          5 * disputesPartial -
          25 * disputesLost -
          5 * canceledOrders,
      reputationMin,
      reputationMax,
    );
  }

  static Future<void> ensureRow(
    Session session,
    Transaction tx,
    String actorId,
    int now,
  ) async {
    await dbExecute(
      session,
      'INSERT INTO reputation '
      '(actor_id, score, completed_orders, disputes_won, disputes_partial, '
      'disputes_lost, canceled_orders, updated_at) '
      'VALUES (@actorId, @score, 0, 0, 0, 0, 0, @now) '
      'ON CONFLICT (actor_id) DO NOTHING',
      params: {'actorId': actorId, 'score': reputationBase, 'now': now},
      tx: tx,
    );
  }

  static Future<ReputationView> adjust(
    Session session,
    Transaction tx,
    String actorId,
    int now, {
    int completedDelta = 0,
    int wonDelta = 0,
    int partialDelta = 0,
    int lostDelta = 0,
    int canceledDelta = 0,
  }) async {
    await ensureRow(session, tx, actorId, now);
    final row = await dbQueryOne(
      session,
      'SELECT * FROM reputation WHERE actor_id = @actorId FOR UPDATE',
      params: {'actorId': actorId},
      tx: tx,
    );
    if (row == null) {
      throw StateError('reputation row missing for $actorId');
    }
    final completed = asInt(row['completed_orders']) + completedDelta;
    final won = asInt(row['disputes_won']) + wonDelta;
    final partial = asInt(row['disputes_partial']) + partialDelta;
    final lost = asInt(row['disputes_lost']) + lostDelta;
    final canceled = asInt(row['canceled_orders']) + canceledDelta;
    final score = computeScore(
      completedOrders: completed,
      disputesWon: won,
      disputesPartial: partial,
      disputesLost: lost,
      canceledOrders: canceled,
    );
    await dbExecute(
      session,
      'UPDATE reputation SET score = @score, completed_orders = @completed, '
      'disputes_won = @won, disputes_partial = @partial, '
      'disputes_lost = @lost, canceled_orders = @canceled, updated_at = @now '
      'WHERE actor_id = @actorId',
      params: {
        'score': score,
        'completed': completed,
        'won': won,
        'partial': partial,
        'lost': lost,
        'canceled': canceled,
        'now': now,
        'actorId': actorId,
      },
      tx: tx,
    );
    return ReputationView(
      actorId: actorId,
      score: score,
      completedOrders: completed,
      disputesWon: won,
      disputesPartial: partial,
      disputesLost: lost,
      canceledOrders: canceled,
      updatedAt: now,
    );
  }

  static Future<ReputationView> get(Session session, String actorId) async {
    final row = await dbQueryOne(
      session,
      'SELECT * FROM reputation WHERE actor_id = @actorId',
      params: {'actorId': actorId},
    );
    if (row != null) return reputationViewFromRow(row);
    final now = nowSeconds();
    return ReputationView(
      actorId: actorId,
      score: reputationBase,
      completedOrders: 0,
      disputesWon: 0,
      disputesPartial: 0,
      disputesLost: 0,
      canceledOrders: 0,
      updatedAt: now,
    );
  }

  static Future<List<ReputationView>> leaderboard(
    Session session, {
    int? limit,
  }) async {
    final take = normalizeLimit(limit ?? 0);
    final rows = await dbQuery(
      session,
      'SELECT * FROM reputation ORDER BY score DESC, completed_orders DESC, '
      'actor_id ASC LIMIT @limit',
      params: {'limit': take},
    );
    return rows.map(reputationViewFromRow).toList();
  }
}
