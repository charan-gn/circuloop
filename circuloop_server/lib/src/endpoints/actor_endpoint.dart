import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/actor_service.dart';

class ActorEndpoint extends Endpoint {
  Future<ActorView> registerActor(
    Session session, {
    required String publicKeyHex,
    String? displayName,
    String? role,
    String? status,
  }) {
    return ActorService.register(
      session,
      publicKeyHex,
      displayName: displayName,
      role: role,
      status: status,
    );
  }

  /// Registers (or updates) an actor from its public key and role.
  Future<ActorView> register(
    Session session, {
    required String publicKeyHex,
    String? role,
    String? displayName,
  }) {
    return ActorService.register(
      session,
      publicKeyHex,
      displayName: displayName,
      role: role,
    );
  }

  Future<ActorView?> getActor(
    Session session, {
    required String actorId,
  }) {
    return ActorService.get(session, actorId);
  }

  Future<List<ActorView>> listActors(Session session, {int? limit}) {
    return ActorService.list(session, limit: limit);
  }

  /// Streams signed notices addressed to [actorId], starting with a snapshot
  /// of persisted notices followed by live updates.
  Stream<NoticeView> watchNotices(
    Session session, {
    required String actorId,
  }) {
    return ActorService.watchNotices(session, actorId);
  }
}
