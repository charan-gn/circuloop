import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:circuloop_server/src/ledger/rate_limiter.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the Part A ledger (smoke)', (sessionBuilder, endpoints) {
    setUp(RateLimiter.instance.reset);

    test('register, create, handover, receive', () async {
      final alice = TestActor.fromSeed(1);
      final bob = TestActor.fromSeed(2);

      final aliceReg = await endpoints.actor
          .register(sessionBuilder, alice.pubkeyData, 'generator');
      expect(aliceReg.actorId, hexEncode(alice.actorId));
      final bobReg = await endpoints.actor
          .register(sessionBuilder, bob.pubkeyData, 'collector');
      expect(bobReg.actorId, hexEncode(bob.actorId));
      // Idempotent registration.
      final again = await endpoints.actor
          .register(sessionBuilder, alice.pubkeyData, 'generator');
      expect(again.id, aliceReg.id);

      final createId = alice.lotCreateId(weightG: 100000);
      final r1 = await endpoints.ledger
          .submit(sessionBuilder, alice.lotCreate(weightG: 100000));
      expect(r1.status, kStatusAccepted);
      expect(r1.reason, kReasonNone);
      expect(r1.seq, 1);
      expect(r1.msgId, hexEncode(createId));

      final lot = await endpoints.lot.getLot(sessionBuilder, bd(createId));
      expect(lot, isNotNull);
      expect(lot!.ownerId, hexEncode(alice.actorId));
      expect(lot.status, 'held');
      expect(lot.weightG, 100000);

      final r2 = await endpoints.ledger
          .submit(sessionBuilder, alice.handover(createId, bob.actorId));
      expect(r2.status, kStatusAccepted);
      expect(r2.seq, 2);
      final inTransit = await endpoints.lot.getLot(sessionBuilder, bd(createId));
      expect(inTransit!.status, 'in_transit');
      expect(inTransit.pendingReceiverId, hexEncode(bob.actorId));

      final r3 = await endpoints.ledger
          .submit(sessionBuilder, bob.receive(createId));
      expect(r3.status, kStatusAccepted);
      expect(r3.seq, 3);
      final held = await endpoints.lot.getLot(sessionBuilder, bd(createId));
      expect(held!.status, 'held');
      expect(held.ownerId, hexEncode(bob.actorId));

      final heldByBob =
          await endpoints.lot.lotsHeldBy(sessionBuilder, bob.actorIdData);
      expect(heldByBob.map((l) => l.lotId), [hexEncode(createId)]);
    });
  });
}
