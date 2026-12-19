import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'domain.dart';
import 'mappers.dart';

class ActorService {
  static Future<ActorView> register(
    Session session,
    String publicKeyHex, {
    String? displayName,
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
        if (cleanName.isNotEmpty &&
            asString(existing['display_name']) != cleanName) {
          final now = nowSeconds();
          await dbExecute(
            session,
            'UPDATE actors SET display_name = @name, updated_at = @now '
            'WHERE actor_id = @actorId',
            params: {'name': cleanName, 'now': now, 'actorId': actorId},
            tx: tx,
          );
          existing['display_name'] = cleanName;
          existing['updated_at'] = now;
        }
        return actorViewFromRow(existing);
      }

      final now = nowSeconds();
      await dbExecute(
        session,
        'INSERT INTO actors (actor_id, public_key, display_name, created_at, updated_at) '
        'VALUES (@actorId, @publicKey, @name, @now, @now)',
        params: {
          'actorId': actorId,
          'publicKey': normalizedKey,
          'name': cleanName,
          'now': now,
        },
        tx: tx,
      );
      return ActorView(
        actorId: actorId,
        publicKeyHex: normalizedKey,
        displayName: cleanName,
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
}
