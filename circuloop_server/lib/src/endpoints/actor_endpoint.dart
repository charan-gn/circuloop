import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/actor_service.dart';

class ActorEndpoint extends Endpoint {
  Future<ActorView> registerActor(
    Session session, {
    required String publicKeyHex,
    String? displayName,
  }) {
    return ActorService.register(
      session,
      publicKeyHex,
      displayName: displayName,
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
}
