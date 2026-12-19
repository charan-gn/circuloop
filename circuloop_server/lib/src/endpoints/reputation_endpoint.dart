import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/reputation_service.dart';

class ReputationEndpoint extends Endpoint {
  Future<ReputationView> score(
    Session session, {
    required String actorId,
  }) {
    return ReputationService.get(session, actorId);
  }

  Future<List<ReputationView>> leaderboard(Session session, {int? limit}) {
    return ReputationService.leaderboard(session, limit: limit);
  }
}
