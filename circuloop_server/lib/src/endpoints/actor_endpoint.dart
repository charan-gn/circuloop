import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../ledger/ledger_service.dart';

/// Actor registration and the per-actor notice stream.
class ActorEndpoint extends Endpoint {
  /// Registers a 33-byte compressed P-256 public key with one of the roles
  /// `generator`, `collector`, `processor`, `recycler`, `repairer`,
  /// `remanufacturer` or `municipal`. Idempotent for the same key and role.
  Future<Actor> register(Session session, ByteData pubkey, String role) =>
      LedgerService.registerActor(session, pubkey, role);

  /// Streams signed notices addressed to `actorId` (8 bytes).
  Stream<Notice> watchNotices(Session session, ByteData actorId) =>
      LedgerService.watchNotices(session, actorId);
}
