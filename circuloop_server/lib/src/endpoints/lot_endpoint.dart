import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/lot_query_service.dart';
import '../services/lot_service.dart';

class LotEndpoint extends Endpoint {
  Future<LotView?> getLot(Session session, {required String lotId}) {
    return LotService.lot(session, lotId);
  }

  Future<LotLineageView?> lineage(Session session, {required String lotId}) {
    return LotQueryService.lineage(session, lotId);
  }

  Future<List<LotView>> lotsHeldBy(
    Session session, {
    required String actorId,
    int? limit,
  }) {
    return LotService.lotsHeldBy(session, actorId, limit: limit);
  }
}
