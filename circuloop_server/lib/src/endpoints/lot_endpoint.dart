import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../ledger/ledger_service.dart';

/// Read-only lot queries for Part A.
class LotEndpoint extends Endpoint {
  /// Returns the current state of a lot (12-byte lot id), or null.
  Future<Lot?> getLot(Session session, ByteData lotId) =>
      LedgerService.getLot(session, lotId);

  /// Returns the full lineage (ancestors, descendants, events) of a lot.
  Future<LineageView> lineage(Session session, ByteData lotId) =>
      LedgerService.lineage(session, lotId);

  /// Returns the lots currently held by an actor (8-byte actor id).
  Future<List<Lot>> lotsHeldBy(Session session, ByteData actorId) =>
      LedgerService.lotsHeldBy(session, actorId);
}
