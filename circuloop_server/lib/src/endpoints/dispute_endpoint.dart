import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/dispute_service.dart';

class DisputeEndpoint extends Endpoint {
  Future<List<DisputeView>> list(
    Session session, {
    String? orderId,
    String? status,
    String? openedByActorId,
    int? limit,
  }) {
    return DisputeService.list(
      session,
      orderId: orderId,
      status: status,
      openedByActorId: openedByActorId,
      limit: limit,
    );
  }

  Future<DisputeView?> get(
    Session session, {
    required String disputeId,
  }) {
    return DisputeService.get(session, disputeId);
  }

  Stream<DisputeView> watch(Session session) {
    return DisputeService.watch(session);
  }
}
