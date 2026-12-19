import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'domain.dart';
import 'ledger_query_service.dart';
import 'mappers.dart';

class ActorService {
  static Future<ActorView> register(
    Session session,
    String publicKeyHex, {
    String? displayName,
    String? role,
    String? status,
  }) async {
    final normalizedKey = WireBytes.normalizePublicKey(publicKeyHex);
    if (!P256Crypto.isValidPublicKey(normalizedKey)) {
      throw LedgerReject(
        RejectCode.badPublicKey,
        'public key is not a valid uncompressed P-256 point',
      );
    }
    final actorId = P256Crypto.actorIdFromPublicKey(normalizedKey);
    final cleanName = (displayName ?? '').trim();
    final cleanRole = (role ?? '').trim().toLowerCase();
    final cleanStatus = (status ?? '').trim().toUpperCase();

    return session.db.transaction((tx) async {
      final existing = await dbQueryOne(
        session,
        'SELECT * FROM actors WHERE actor_id = @actorId',
        params: {'actorId': actorId},
        tx: tx,
      );
      if (existing != null) {
        if (asString(existing['public_key']) != normalizedKey) {
          throw LedgerReject(
            RejectCode.actorExists,
            'actor id is already registered with a different public key',
          );
        }
        final updates = <String>[];
        final params = <String, Object?>{'actorId': actorId};
        var changed = false;
        if (cleanName.isNotEmpty &&
            asString(existing['display_name']) != cleanName) {
          updates.add('display_name = @name');
          params['name'] = cleanName;
          existing['display_name'] = cleanName;
          changed = true;
        }
        if (cleanRole.isNotEmpty && asString(existing['role']) != cleanRole) {
          updates.add('role = @role');
          params['role'] = cleanRole;
          existing['role'] = cleanRole;
          changed = true;
        }
        if (cleanStatus.isNotEmpty &&
            asString(existing['status']) != cleanStatus) {
          updates.add('status = @status');
          params['status'] = cleanStatus;
          existing['status'] = cleanStatus;
          changed = true;
        }
        if (changed) {
          final now = nowSeconds();
          updates.add('updated_at = @now');
          params['now'] = now;
          await dbExecute(
            session,
            'UPDATE actors SET ${updates.join(', ')} WHERE actor_id = @actorId',
            params: params,
            tx: tx,
          );
          existing['updated_at'] = now;
        }
        return actorViewFromRow(existing);
      }

      final now = nowSeconds();
      final actorRole = cleanRole.isEmpty ? 'household' : cleanRole;
      final actorStatus = cleanStatus.isEmpty ? 'ACTIVE' : cleanStatus;
      await dbExecute(
        session,
        'INSERT INTO actors (actor_id, public_key, display_name, role, status, '
        'created_at, updated_at) '
        'VALUES (@actorId, @publicKey, @name, @role, @status, @now, @now)',
        params: {
          'actorId': actorId,
          'publicKey': normalizedKey,
          'name': cleanName,
          'role': actorRole,
          'status': actorStatus,
          'now': now,
        },
        tx: tx,
      );
      return ActorView(
        actorId: actorId,
        publicKeyHex: normalizedKey,
        displayName: cleanName,
        role: actorRole,
        status: actorStatus,
        createdAt: now,
      );
    });
  }

  static Future<ActorView?> get(Session session, String actorId) async {
    final row = await dbQueryOne(
      session,
      'SELECT * FROM actors WHERE actor_id = @actorId',
      params: {'actorId': actorId},
    );
    return row == null ? null : actorViewFromRow(row);
  }

  static Future<List<ActorView>> list(Session session, {int? limit}) async {
    final take = normalizeLimit(limit ?? 0);
    final rows = await dbQuery(
      session,
      'SELECT * FROM actors ORDER BY created_at DESC, actor_id ASC LIMIT @limit',
      params: {'limit': take},
    );
    return rows.map(actorViewFromRow).toList();
  }

  static Future<Map<String, dynamic>> requireActor(
    Session session,
    String actorId, {
    Transaction? tx,
  }) async {
    final row = await dbQueryOne(
      session,
      'SELECT * FROM actors WHERE actor_id = @actorId',
      params: {'actorId': actorId},
      tx: tx,
    );
    if (row == null) {
      throw LedgerReject(
        RejectCode.unknownActor,
        'actor $actorId is not registered',
      );
    }
    return row;
  }

  /// Snapshot of recent signed notices for [actorId], followed by live updates.
  static Stream<NoticeView> watchNotices(Session session, String actorId) async* {
    final updates = session.messages.createStream<NoticeView>(
      noticeWatchChannel(actorId),
    );
    final seen = <String>{};
    final snapshot = await LedgerQueryService.noticesForActor(session, actorId);
    for (final notice in snapshot) {
      if (seen.add(notice.noticeId)) yield notice;
    }
    await for (final update in updates) {
      if (update.noticeId.isNotEmpty && seen.add(update.noticeId)) {
        yield update;
      }
    }
  }
}
