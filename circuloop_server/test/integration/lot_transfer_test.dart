import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:circuloop_server/src/generated/protocol.dart';
import 'package:circuloop_server/src/ledger/ledger_crypto.dart'
    show LedgerKeys;
import 'package:circuloop_server/src/ledger/rate_limiter.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the Part A ledger lot transfer rules', (
    sessionBuilder,
    endpoints,
  ) {
    setUp(RateLimiter.instance.reset);

    final ledgerKeys = LedgerKeys.fromPrivateKeyHex(
      '03a107bff3ce10be1d70dd18e74bc09967e4d6309ba50d5f1ddc8664125531b8',
    );

    Future<TestActor> register(TestActor actor, String role) async {
      await endpoints.actor.register(sessionBuilder, actor.pubkeyData, role);
      return actor;
    }

    Future<Receipt> submit(ByteData message) =>
        endpoints.ledger.submit(sessionBuilder, message);

    ByteData create({
      required TestActor actor,
      int material = 0,
      int condition = 0,
      int grade = 1,
      int contaminationBps = 250,
      required int weightG,
      int ts = 1795000000,
    }) =>
        actor.lotCreate(
          material: material,
          condition: condition,
          grade: grade,
          contaminationBps: contaminationBps,
          weightG: weightG,
          ts: ts,
        );

    test('LOT_CREATE validates every field and stores a held lot', () async {
      final alice = await register(TestActor.fromSeed(20), 'generator');

      final rejected = <({ByteData message, int reason, int ts})>[
        (
          message: create(actor: alice, material: 8, weightG: 100, ts: 1795000001),
          reason: kReasonInvalidMaterial,
          ts: 1795000001,
        ),
        (
          message: create(actor: alice, condition: 3, weightG: 100, ts: 1795000002),
          reason: kReasonInvalidCondition,
          ts: 1795000002,
        ),
        (
          message: create(actor: alice, grade: 5, weightG: 100, ts: 1795000003),
          reason: kReasonInvalidGrade,
          ts: 1795000003,
        ),
        (
          message: create(
              actor: alice,
              contaminationBps: 10001,
              weightG: 100,
              ts: 1795000004),
          reason: kReasonInvalidContamination,
          ts: 1795000004,
        ),
        (
          message: create(
              actor: alice,
              grade: 1,
              contaminationBps: 1000,
              weightG: 100,
              ts: 1795000005),
          reason: kReasonGradeMismatch,
          ts: 1795000005,
        ),
        (
          message: create(actor: alice, weightG: 0, ts: 1795000006),
          reason: kReasonInvalidWeight,
          ts: 1795000006,
        ),
      ];

      for (var i = 0; i < rejected.length; i++) {
        final receipt = await submit(rejected[i].message);
        expect(receipt.status, kStatusRejected, reason: 'case $i');
        expect(receipt.reason, rejected[i].reason, reason: 'case $i');
        expect(receipt.seq, i + 1);
        expect(receipt.type, kTypeLotCreate);
        expect(verify(ledgerKeys.pubkey, hexDecode(receipt.signedBytes)), isTrue);
        final stored =
            await endpoints.ledger.getReceipt(sessionBuilder, bdHex(receipt.msgId));
        expect(stored, isNotNull);
        expect(stored!.reason, rejected[i].reason);
        expect(stored.seq, i + 1);
      }

      // Rejected creates did not create lots.
      final badLotId = alice.lotCreateId(material: 8, weightG: 100, ts: 1795000001);
      expect(await endpoints.lot.getLot(sessionBuilder, bd(badLotId)), isNull);
      final mismatchLotId = alice.lotCreateId(
          grade: 1, contaminationBps: 1000, weightG: 100, ts: 1795000005);
      expect(
          await endpoints.lot.getLot(sessionBuilder, bd(mismatchLotId)), isNull);

      // Valid create (grade B band, repairable, 5000 g).
      final valid = create(
        actor: alice,
        material: 0,
        condition: 1,
        grade: 2,
        contaminationBps: 1000,
        weightG: 5000,
        ts: 1795000007,
      );
      final accepted = await submit(valid);
      expect(accepted.status, kStatusAccepted);
      expect(accepted.reason, kReasonNone);
      expect(accepted.seq, rejected.length + 1);
      final lotId = alice.lotCreateId(
        material: 0,
        condition: 1,
        grade: 2,
        contaminationBps: 1000,
        weightG: 5000,
        ts: 1795000007,
      );
      expect(accepted.msgId, hexEncode(lotId));

      final lot = await endpoints.lot.getLot(sessionBuilder, bd(lotId));
      expect(lot, isNotNull);
      expect(lot!.lotId, hexEncode(lotId));
      expect(lot.material, 0);
      expect(lot.condition, 1);
      expect(lot.grade, 2);
      expect(lot.contaminationBps, 1000);
      expect(lot.weightG, 5000);
      expect(lot.ownerId, hexEncode(alice.actorId));
      expect(lot.status, 'held');
      expect(lot.pendingReceiverId, isNull);
      expect(lot.pendingSenderId, isNull);
      expect(lot.originMsgId, hexEncode(lotId));

      // Sequencing: six rejected entries then one accepted entry.
      final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 20);
      expect(page.entries.map((e) => e.seq),
          List.generate(7, (i) => i + 1));
      expect(page.entries.map((e) => e.statusCode), [
        for (var i = 0; i < rejected.length; i++) kStatusRejected,
        kStatusAccepted,
      ]);
      expect(page.entries.map((e) => e.reasonCode), [
        for (final r in rejected) r.reason,
        kReasonNone,
      ]);
    });

    test('address rules reject toId on create/receive/split/merge/process and '
        'missing/self/unknown recipients on handover', () async {
      final alice = await register(TestActor.fromSeed(30), 'generator');
      final bob = await register(TestActor.fromSeed(31), 'collector');

      // CREATE with toId -> invalid_addressing.
      final createBodyBytes = lotCreateBody(
        material: 0,
        condition: 0,
        grade: 1,
        contaminationBps: 250,
        weightG: 500,
      );
      final createToBob = alice.signed(
        type: kTypeLotCreate,
        ts: 1795000010,
        toId: bob.actorId,
        body: createBodyBytes,
      );
      final createToBobId = alice.idOf(
        type: kTypeLotCreate,
        ts: 1795000010,
        toId: bob.actorId,
        body: createBodyBytes,
      );
      final r1 = await submit(ByteData.sublistView(createToBob));
      expect(r1.status, kStatusRejected);
      expect(r1.reason, kReasonInvalidAddressing);
      expect(r1.seq, 1);
      expect(await endpoints.lot.getLot(sessionBuilder, bd(createToBobId)), isNull);

      // Valid create.
      final lotId = alice.lotCreateId(weightG: 1000);
      final created = await submit(alice.lotCreate(weightG: 1000));
      expect(created.status, kStatusAccepted);
      expect(created.seq, 2);

      // HANDOVER without toId -> invalid_addressing.
      final noTo = alice.signed(
        type: kTypeLotHandover,
        ts: 1795000101,
        body: lotHandoverBody(lotId),
      );
      final rNoTo = await submit(ByteData.sublistView(noTo));
      expect(rNoTo.status, kStatusRejected);
      expect(rNoTo.reason, kReasonInvalidAddressing);
      expect(rNoTo.seq, 3);

      // HANDOVER to self -> invalid_addressing.
      final rSelf =
          await submit(alice.handover(lotId, alice.actorId, ts: 1795000102));
      expect(rSelf.status, kStatusRejected);
      expect(rSelf.reason, kReasonInvalidAddressing);
      expect(rSelf.seq, 4);

      // HANDOVER to an unknown recipient -> unknown_actor.
      final unknownRecipient = Uint8List.fromList([0xDE, 0xAD, 0xBE, 0xEF, 1, 2, 3, 4]);
      final rUnknown =
          await submit(alice.handover(lotId, unknownRecipient, ts: 1795000103));
      expect(rUnknown.status, kStatusRejected);
      expect(rUnknown.reason, kReasonUnknownActor);
      expect(rUnknown.seq, 5);

      // RECEIVE with toId -> invalid_addressing.
      final receiveToAlice = bob.signed(
        type: kTypeLotReceive,
        ts: 1795000201,
        toId: alice.actorId,
        body: lotReceiveBody(lotId),
      );
      final rReceive = await submit(ByteData.sublistView(receiveToAlice));
      expect(rReceive.status, kStatusRejected);
      expect(rReceive.reason, kReasonInvalidAddressing);
      expect(rReceive.seq, 6);

      // SPLIT with toId -> invalid_addressing.
      final splitToBob = alice.signed(
        type: kTypeLotSplit,
        ts: 1795000301,
        toId: bob.actorId,
        body: lotSplitBody(parentLotId: lotId, childWeightsG: [500, 500]),
      );
      final rSplit = await submit(ByteData.sublistView(splitToBob));
      expect(rSplit.status, kStatusRejected);
      expect(rSplit.reason, kReasonInvalidAddressing);
      expect(rSplit.seq, 7);

      // MERGE with toId -> invalid_addressing.
      final mergeToBob = alice.signed(
        type: kTypeLotMerge,
        ts: 1795000401,
        toId: bob.actorId,
        body: lotMergeBody(outputWeightG: 1000, inputLotIds: [lotId, lotId]),
      );
      final rMerge = await submit(ByteData.sublistView(mergeToBob));
      expect(rMerge.status, kStatusRejected);
      expect(rMerge.reason, kReasonInvalidAddressing);
      expect(rMerge.seq, 8);

      // PROCESS with toId -> invalid_addressing.
      final processToBob = alice.signed(
        type: kTypeLotProcess,
        ts: 1795000501,
        toId: bob.actorId,
        body: lotProcessBody(
          process: 1,
          inputLotId: lotId,
          outputs: const [
            LotProcessOutput(
                material: 0, grade: 1, contaminationBps: 250, weightG: 100),
          ],
        ),
      );
      final rProcess = await submit(ByteData.sublistView(processToBob));
      expect(rProcess.status, kStatusRejected);
      expect(rProcess.reason, kReasonInvalidAddressing);
      expect(rProcess.seq, 9);

      // The lot was never moved by any of the rejected messages.
      final lot = await endpoints.lot.getLot(sessionBuilder, bd(lotId));
      expect(lot!.status, 'held');
      expect(lot.ownerId, hexEncode(alice.actorId));
      expect(lot.pendingReceiverId, isNull);
    });

    test('handover/receive state machine enforces ownership and receiver',
        () async {
      final alice = await register(TestActor.fromSeed(40), 'generator');
      final bob = await register(TestActor.fromSeed(41), 'collector');
      final carol = await register(TestActor.fromSeed(42), 'recycler');

      final lotId = alice.lotCreateId(weightG: 1000);
      expect((await submit(alice.lotCreate(weightG: 1000))).seq, 1);

      // Only the owner can hand over.
      final notOwner =
          await submit(bob.handover(lotId, carol.actorId, ts: 1795000101));
      expect(notOwner.status, kStatusRejected);
      expect(notOwner.reason, kReasonNotOwner);
      expect(notOwner.seq, 2);

      // Owner hands over to bob -> in_transit.
      final handover1 = await submit(alice.handover(lotId, bob.actorId, ts: 1795000102));
      expect(handover1.status, kStatusAccepted);
      expect(handover1.seq, 3);
      var lot = (await endpoints.lot.getLot(sessionBuilder, bd(lotId)))!;
      expect(lot.status, 'in_transit');
      expect(lot.ownerId, hexEncode(alice.actorId));
      expect(lot.pendingReceiverId, hexEncode(bob.actorId));
      expect(lot.pendingSenderId, hexEncode(alice.actorId));

      // Cannot hand over a lot that is already in transit.
      final inTransit =
          await submit(alice.handover(lotId, carol.actorId, ts: 1795000103));
      expect(inTransit.status, kStatusRejected);
      expect(inTransit.reason, kReasonLotNotHeld);
      expect(inTransit.seq, 4);

      // Only the designated receiver can receive.
      final wrongReceiver1 = await submit(carol.receive(lotId, ts: 1795000201));
      expect(wrongReceiver1.status, kStatusRejected);
      expect(wrongReceiver1.reason, kReasonWrongReceiver);
      expect(wrongReceiver1.seq, 5);

      // Bob receives -> held by bob.
      final received1 = await submit(bob.receive(lotId, ts: 1795000202));
      expect(received1.status, kStatusAccepted);
      expect(received1.seq, 6);
      lot = (await endpoints.lot.getLot(sessionBuilder, bd(lotId)))!;
      expect(lot.status, 'held');
      expect(lot.ownerId, hexEncode(bob.actorId));
      expect(lot.pendingReceiverId, isNull);
      expect(lot.pendingSenderId, isNull);

      // Previous owner no longer owns the lot.
      final oldOwner =
          await submit(alice.handover(lotId, carol.actorId, ts: 1795000104));
      expect(oldOwner.status, kStatusRejected);
      expect(oldOwner.reason, kReasonNotOwner);
      expect(oldOwner.seq, 7);

      // Bob hands over to carol; bob cannot receive his own handover.
      final handover2 = await submit(bob.handover(lotId, carol.actorId, ts: 1795000105));
      expect(handover2.status, kStatusAccepted);
      expect(handover2.seq, 8);
      final wrongReceiver2 = await submit(bob.receive(lotId, ts: 1795000204));
      expect(wrongReceiver2.status, kStatusRejected);
      expect(wrongReceiver2.reason, kReasonWrongReceiver);
      expect(wrongReceiver2.seq, 9);

      // Carol receives -> held by carol.
      final received2 = await submit(carol.receive(lotId, ts: 1795000205));
      expect(received2.status, kStatusAccepted);
      expect(received2.seq, 10);
      lot = (await endpoints.lot.getLot(sessionBuilder, bd(lotId)))!;
      expect(lot.status, 'held');
      expect(lot.ownerId, hexEncode(carol.actorId));

      final bobAfter =
          await submit(bob.handover(lotId, alice.actorId, ts: 1795000106));
      expect(bobAfter.status, kStatusRejected);
      expect(bobAfter.reason, kReasonNotOwner);
      expect(bobAfter.seq, 11);

      // Event history matches the accepted life cycle (rejected messages add
      // no events).
      final lineage = await endpoints.lot.lineage(sessionBuilder, bd(lotId));
      expect(lineage.events.map((e) => '${e.eventType}:${e.seq}'), [
        'created:1',
        'handover:3',
        'received:6',
        'handover:8',
        'received:10',
      ]);
      expect(lineage.events.map((e) => e.actorId), [
        hexEncode(alice.actorId),
        hexEncode(alice.actorId),
        hexEncode(bob.actorId),
        hexEncode(bob.actorId),
        hexEncode(carol.actorId),
      ]);

      // Only carol holds the lot now.
      expect(await endpoints.lot.lotsHeldBy(sessionBuilder, alice.actorIdData),
          isEmpty);
      expect(await endpoints.lot.lotsHeldBy(sessionBuilder, bob.actorIdData),
          isEmpty);
      final carolLots =
          await endpoints.lot.lotsHeldBy(sessionBuilder, carol.actorIdData);
      expect(carolLots.map((l) => l.lotId), [hexEncode(lotId)]);
      expect(carolLots.single.weightG, 1000);
    });

    test('out-of-order LOT_RECEIVE before LOT_HANDOVER stays pending then '
        'applies with the same seq when the handover arrives', () async {
      final alice = await register(TestActor.fromSeed(50), 'generator');
      final bob = await register(TestActor.fromSeed(51), 'collector');

      final lotId = alice.lotCreateId(weightG: 1000);
      expect((await submit(alice.lotCreate(weightG: 1000))).seq, 1);

      final receiveId = bob.idOf(
        type: kTypeLotReceive,
        ts: 1795000200,
        body: lotReceiveBody(lotId),
      );
      final pending = await submit(bob.receive(lotId));
      expect(pending.status, kStatusPending);
      expect(pending.reason, kReasonDependencyMissing);
      expect(pending.seq, 2);
      expect(pending.msgId, hexEncode(receiveId));
      expect(verify(ledgerKeys.pubkey, hexDecode(pending.signedBytes)), isTrue);
      final pendingBody = decodeBody(
        kTypeReceipt,
        decode(hexDecode(pending.signedBytes)).body,
      );
      expect(pendingBody['status'], kStatusPending);
      expect(pendingBody['reason'], kReasonDependencyMissing);
      expect(pendingBody['seq'], 2);

      final storedPending =
          await endpoints.ledger.getReceipt(sessionBuilder, bd(receiveId));
      expect(storedPending!.signedBytes, pending.signedBytes);

      // The pending entry is in the ledger as the next seq.
      var page = await endpoints.ledger.syncSince(sessionBuilder, 0, 10);
      expect(page.headSeq, 2);
      expect(page.entries.map((e) => e.seq), [1, 2]);
      expect(page.entries.last.status, 'pending');
      expect(page.entries.last.statusCode, kStatusPending);
      expect(page.entries.last.reasonCode, kReasonDependencyMissing);

      // Resubmitting the pending message returns the same stored receipt.
      final pendingAgain = await submit(bob.receive(lotId));
      expect(pendingAgain.signedBytes, pending.signedBytes);
      expect(pendingAgain.seq, 2);
      expect((await endpoints.ledger.syncSince(sessionBuilder, 0, 10)).headSeq, 2);

      // Handover arrives at seq 3; the pending receive applies inline.
      final handover = await submit(alice.handover(lotId, bob.actorId));
      expect(handover.status, kStatusAccepted);
      expect(handover.seq, 3);

      final resolved =
          await endpoints.ledger.getReceipt(sessionBuilder, bd(receiveId));
      expect(resolved!.status, kStatusAccepted);
      expect(resolved.reason, kReasonNone);
      expect(resolved.seq, 2);
      expect(resolved.signedBytes, isNot(pending.signedBytes));
      expect(resolved.head8, pending.head8); // entry hash never changes
      expect(verify(ledgerKeys.pubkey, hexDecode(resolved.signedBytes)), isTrue);
      final resolvedBody = decodeBody(
        kTypeReceipt,
        decode(hexDecode(resolved.signedBytes)).body,
      );
      expect(resolvedBody['status'], kStatusAccepted);
      expect(resolvedBody['reason'], kReasonNone);
      expect(resolvedBody['seq'], 2);
      expect(hexEncode(resolvedBody['head8'] as List<int>), resolved.head8);

      page = await endpoints.ledger.syncSince(sessionBuilder, 0, 10);
      expect(page.headSeq, 3);
      expect(page.entries.map((e) => e.seq), [1, 2, 3]);
      expect(page.entries.map((e) => e.status),
          ['accepted', 'accepted', 'accepted']);

      final lot = (await endpoints.lot.getLot(sessionBuilder, bd(lotId)))!;
      expect(lot.status, 'held');
      expect(lot.ownerId, hexEncode(bob.actorId));
      expect(lot.pendingReceiverId, isNull);
      expect(lot.pendingSenderId, isNull);

      final lineage = await endpoints.lot.lineage(sessionBuilder, bd(lotId));
      expect(lineage.events.map((e) => '${e.eventType}:${e.seq}'),
          ['created:1', 'received:2', 'handover:3']);

      // Resubmitting after resolution returns the final stored receipt.
      final afterResolve = await submit(bob.receive(lotId));
      expect(afterResolve.signedBytes, resolved.signedBytes);
      expect(afterResolve.status, kStatusAccepted);
      expect(afterResolve.seq, 2);
    });

    test('pending handover and receive chain resolve when the create arrives',
        () async {
      final alice = await register(TestActor.fromSeed(60), 'generator');
      final bob = await register(TestActor.fromSeed(61), 'collector');

      final createId = alice.lotCreateId(weightG: 800, ts: 1795000010);
      final handoverId = alice.idOf(
        type: kTypeLotHandover,
        ts: 1795000110,
        toId: bob.actorId,
        body: lotHandoverBody(createId),
      );
      final receiveId = bob.idOf(
        type: kTypeLotReceive,
        ts: 1795000210,
        body: lotReceiveBody(createId),
      );

      final rHandover =
          await submit(alice.handover(createId, bob.actorId, ts: 1795000110));
      expect(rHandover.status, kStatusPending);
      expect(rHandover.reason, kReasonDependencyMissing);
      expect(rHandover.seq, 1);

      final rReceive = await submit(bob.receive(createId, ts: 1795000210));
      expect(rReceive.status, kStatusPending);
      expect(rReceive.reason, kReasonDependencyMissing);
      expect(rReceive.seq, 2);

      // Create arrives last; both pending messages resolve in FIFO order, and
      // the receive sees the state written by the retried handover.
      final rCreate = await submit(alice.lotCreate(weightG: 800, ts: 1795000010));
      expect(rCreate.status, kStatusAccepted);
      expect(rCreate.seq, 3);

      final finalHandover =
          await endpoints.ledger.getReceipt(sessionBuilder, bd(handoverId));
      final finalReceive =
          await endpoints.ledger.getReceipt(sessionBuilder, bd(receiveId));
      expect(finalHandover!.status, kStatusAccepted);
      expect(finalHandover.seq, 1);
      expect(finalReceive!.status, kStatusAccepted);
      expect(finalReceive.seq, 2);

      final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 10);
      expect(page.headSeq, 3);
      expect(page.entries.map((e) => e.seq), [1, 2, 3]);
      expect(page.entries.map((e) => e.status),
          ['accepted', 'accepted', 'accepted']);

      final lot = (await endpoints.lot.getLot(sessionBuilder, bd(createId)))!;
      expect(lot.status, 'held');
      expect(lot.ownerId, hexEncode(bob.actorId));
      expect(lot.weightG, 800);
      expect(lot.pendingReceiverId, isNull);
      expect(lot.pendingSenderId, isNull);

      final lineage = await endpoints.lot.lineage(sessionBuilder, bd(createId));
      expect(lineage.events.map((e) => '${e.eventType}:${e.seq}'), [
        'handover:1',
        'received:2',
        'created:3',
      ]);
    });

    test('pending message expires as rejected dependency_missing after 5 '
        'forced retries; sweep respects backoff', () async {
      final alice = await register(TestActor.fromSeed(70), 'generator');
      final bob = await register(TestActor.fromSeed(71), 'collector');

      final lotId = alice.lotCreateId(weightG: 1000);
      expect((await submit(alice.lotCreate(weightG: 1000))).seq, 1);

      // --- Backoff: a fresh pending message survives repeated fast sweeps.
      final sweepMsgId = bob.idOf(
        type: kTypeLotReceive,
        ts: 1795000200,
        body: lotReceiveBody(lotId),
      );
      final pending = await submit(bob.receive(lotId));
      expect(pending.status, kStatusPending);
      expect(pending.seq, 2);

      for (var i = 0; i < 3; i++) {
        await endpoints.futureCalls.retryPending.sweep(sessionBuilder);
        final stillPending =
            await endpoints.ledger.getReceipt(sessionBuilder, bd(sweepMsgId));
        expect(stillPending!.status, kStatusPending, reason: 'sweep $i');
      }

      // --- Forced retries: 4 attempts keep it pending, the 5th rejects it.
      for (var attempt = 1; attempt <= 4; attempt++) {
        await endpoints.futureCalls.retryPending
            .retryOne(sessionBuilder, hexEncode(sweepMsgId));
        final receipt =
            await endpoints.ledger.getReceipt(sessionBuilder, bd(sweepMsgId));
        expect(receipt!.status, kStatusPending, reason: 'attempt $attempt');
        expect(receipt.reason, kReasonDependencyMissing);
        expect(receipt.seq, 2);
      }

      await endpoints.futureCalls.retryPending
          .retryOne(sessionBuilder, hexEncode(sweepMsgId));

      final expired =
          await endpoints.ledger.getReceipt(sessionBuilder, bd(sweepMsgId));
      expect(expired!.status, kStatusRejected);
      expect(expired.reason, kReasonDependencyMissing);
      expect(expired.seq, 2);
      expect(expired.signedBytes, isNot(pending.signedBytes));
      expect(verify(ledgerKeys.pubkey, hexDecode(expired.signedBytes)), isTrue);

      final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 10);
      expect(page.entries.map((e) => e.seq), [1, 2]);
      expect(page.entries.last.status, 'rejected');
      expect(page.entries.last.statusCode, kStatusRejected);
      expect(page.entries.last.reasonCode, kReasonDependencyMissing);

      // A further retry is a no-op, and resubmission returns the stored
      // rejected receipt.
      await endpoints.futureCalls.retryPending
          .retryOne(sessionBuilder, hexEncode(sweepMsgId));
      final afterNoop =
          await endpoints.ledger.getReceipt(sessionBuilder, bd(sweepMsgId));
      expect(afterNoop!.signedBytes, expired.signedBytes);
      final resubmitted = await submit(bob.receive(lotId));
      expect(resubmitted.signedBytes, expired.signedBytes);
      expect(resubmitted.status, kStatusRejected);

      // The lot was never moved.
      final lot = (await endpoints.lot.getLot(sessionBuilder, bd(lotId)))!;
      expect(lot.status, 'held');
      expect(lot.ownerId, hexEncode(alice.actorId));
    });
  });
}
