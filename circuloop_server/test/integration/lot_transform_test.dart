import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:circuloop_server/src/generated/protocol.dart';
import 'package:circuloop_server/src/ledger/rate_limiter.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the Part A ledger lot transform rules', (
    sessionBuilder,
    endpoints,
  ) {
    setUp(RateLimiter.instance.reset);

    Future<TestActor> register(TestActor actor, String role) async {
      await endpoints.actor.register(sessionBuilder, actor.pubkeyData, role);
      return actor;
    }

    Future<Receipt> submit(ByteData message) =>
        endpoints.ledger.submit(sessionBuilder, message);

    test('LOT_SPLIT consumes the parent, creates derived children and '
        'enforces mass balance', () async {
      final alice = await register(TestActor.fromSeed(80), 'generator');
      final bob = await register(TestActor.fromSeed(81), 'collector');

      final parentId = alice.lotCreateId(weightG: 1000);
      expect((await submit(alice.lotCreate(weightG: 1000))).seq, 1);

      // Not owner.
      final notOwner = await submit(
          bob.split(parentId, [500, 500], ts: 1795000301));
      expect(notOwner.status, kStatusRejected);
      expect(notOwner.reason, kReasonNotOwner);
      expect(notOwner.seq, 2);

      // Child weights exceed the parent mass.
      final tooMuch = await submit(
          alice.split(parentId, [600, 500], ts: 1795000302));
      expect(tooMuch.status, kStatusRejected);
      expect(tooMuch.reason, kReasonMassBalanceViolation);
      expect(tooMuch.seq, 3);

      // Zero-weight child.
      final zeroChild = await submit(
          alice.split(parentId, [0, 1000], ts: 1795000303));
      expect(zeroChild.status, kStatusRejected);
      expect(zeroChild.reason, kReasonInvalidWeight);
      expect(zeroChild.seq, 4);

      // Parent is untouched by rejected splits.
      var parent = (await endpoints.lot.getLot(sessionBuilder, bd(parentId)))!;
      expect(parent.status, 'held');
      expect(parent.ownerId, hexEncode(alice.actorId));

      // Valid split (sum equals parent mass).
      const weights = [300, 700];
      final splitMsgId = alice.idOf(
        type: kTypeLotSplit,
        ts: 1795000300,
        body: lotSplitBody(parentLotId: parentId, childWeightsG: weights),
      );
      final child0 = childLotId('split', splitMsgId, 0);
      final child1 = childLotId('split', splitMsgId, 1);
      expect(hexEncode(child0), isNot(hexEncode(child1)));
      expect(hexEncode(child0), isNot(hexEncode(parentId)));

      final accepted =
          await submit(alice.split(parentId, weights, ts: 1795000300));
      expect(accepted.status, kStatusAccepted);
      expect(accepted.reason, kReasonNone);
      expect(accepted.seq, 5);

      parent = (await endpoints.lot.getLot(sessionBuilder, bd(parentId)))!;
      expect(parent.status, 'consumed');
      expect(parent.weightG, 1000);

      for (var i = 0; i < 2; i++) {
        final childHex = hexEncode(i == 0 ? child0 : child1);
        final child = (await endpoints.lot.getLot(sessionBuilder, bdHex(childHex)))!;
        expect(child.lotId, childHex);
        expect(child.material, 0);
        expect(child.condition, 0);
        expect(child.grade, 1);
        expect(child.contaminationBps, 250);
        expect(child.weightG, weights[i]);
        expect(child.ownerId, hexEncode(alice.actorId));
        expect(child.status, 'held');
        expect(child.originMsgId, hexEncode(splitMsgId));
        expect(child.pendingReceiverId, isNull);
      }

      // Splitting a consumed parent is rejected.
      final consumed = await submit(
          alice.split(parentId, [100, 100], ts: 1795000304));
      expect(consumed.status, kStatusRejected);
      expect(consumed.reason, kReasonAlreadyConsumed);
      expect(consumed.seq, 6);

      // Parent lineage shows descendants and split events.
      final parentLineage =
          await endpoints.lot.lineage(sessionBuilder, bd(parentId));
      expect(parentLineage.ancestors, isEmpty);
      expect(parentLineage.descendants.map((l) => l.lotId),
          [hexEncode(child0), hexEncode(child1)]);
      expect(
          parentLineage.events.map((e) => e.eventType),
          ['created', 'split', 'split_child', 'split_child']);
      final splitEvent = parentLineage.events[1];
      expect(splitEvent.seq, 5);
      expect(splitEvent.lotId, hexEncode(parentId));
      expect(splitEvent.weightG, 1000);
      expect(splitEvent.childLotIds,
          [hexEncode(child0), hexEncode(child1)]);
      expect(parentLineage.events[2].parentLotIds, [hexEncode(parentId)]);
      expect(parentLineage.events[2].weightG, 300);
      expect(parentLineage.events[3].parentLotIds, [hexEncode(parentId)]);
      expect(parentLineage.events[3].weightG, 700);

      final childLineage =
          await endpoints.lot.lineage(sessionBuilder, bd(child0));
      expect(childLineage.ancestors.map((l) => l.lotId), [hexEncode(parentId)]);
      expect(childLineage.descendants, isEmpty);
      expect(childLineage.events.map((e) => e.eventType),
          ['created', 'split', 'split_child']);
    });

    test('LOT_MERGE aggregates inputs, checks tolerance/material/ownership and '
        'derives the output lot', () async {
      final alice = await register(TestActor.fromSeed(90), 'generator');
      final bob = await register(TestActor.fromSeed(91), 'collector');

      // Lot A: material 0, condition recycle_only(2), grade B, 1000 bps, 3000 g.
      final idA = alice.lotCreateId(
          condition: 2, grade: 2, contaminationBps: 1000, weightG: 3000);
      expect(
          (await submit(alice.lotCreate(
                  condition: 2,
                  grade: 2,
                  contaminationBps: 1000,
                  weightG: 3000)))
              .seq,
          1);
      // Lot B: material 0, condition reusable(0), grade A, 100 bps, 1000 g.
      final idB = alice.lotCreateId(
          grade: 1,
          contaminationBps: 100,
          weightG: 1000,
          ts: 1795000001);
      expect(
          (await submit(alice.lotCreate(
                  grade: 1,
                  contaminationBps: 100,
                  weightG: 1000,
                  ts: 1795000001)))
              .seq,
          2);

      // Not owner.
      final notOwner = await submit(
          bob.merge(4000, [idA, idB], ts: 1795000399));
      expect(notOwner.status, kStatusRejected);
      expect(notOwner.reason, kReasonNotOwner);
      expect(notOwner.seq, 3);

      // Duplicate input lot ids.
      final duplicate =
          await submit(alice.merge(4000, [idA, idA], ts: 1795000398));
      expect(duplicate.status, kStatusRejected);
      expect(duplicate.reason, kReasonInvalidMerge);
      expect(duplicate.seq, 4);

      // Tolerance = max(1, floor(4000 * 50 / 10000)) = 20 g.
      final overTolerance =
          await submit(alice.merge(4021, [idA, idB], ts: 1795000397));
      expect(overTolerance.status, kStatusRejected);
      expect(overTolerance.reason, kReasonMergeVarianceExceeded);
      expect(overTolerance.seq, 5);

      // Exactly at tolerance (diff = 20) is accepted.
      final mergeMsgId = alice.idOf(
        type: kTypeLotMerge,
        ts: 1795000396,
        body: lotMergeBody(outputWeightG: 4020, inputLotIds: [idA, idB]),
      );
      final outputId = childLotId('merge', mergeMsgId, 0);
      final accepted =
          await submit(alice.merge(4020, [idA, idB], ts: 1795000396));
      expect(accepted.status, kStatusAccepted);
      expect(accepted.reason, kReasonNone);
      expect(accepted.seq, 6);

      final lotA = (await endpoints.lot.getLot(sessionBuilder, bd(idA)))!;
      final lotB = (await endpoints.lot.getLot(sessionBuilder, bd(idB)))!;
      expect(lotA.status, 'consumed');
      expect(lotB.status, 'consumed');

      final output =
          (await endpoints.lot.getLot(sessionBuilder, bd(outputId)))!;
      expect(output.lotId, hexEncode(outputId));
      expect(output.material, 0);
      // Worst (highest) condition id wins: max(2, 0) = 2.
      expect(output.condition, 2);
      // Weighted contamination: floor((1000*3000 + 100*1000) / 4000) = 775.
      expect(output.contaminationBps, 775);
      expect(output.grade, gradeForContaminationBps(775));
      expect(output.grade, 2);
      expect(output.weightG, 4020);
      expect(output.ownerId, hexEncode(alice.actorId));
      expect(output.status, 'held');
      expect(output.originMsgId, hexEncode(mergeMsgId));

      // Merging already-consumed inputs is rejected.
      final consumed = await submit(alice.merge(4000, [idA, idB], ts: 1795000395));
      expect(consumed.status, kStatusRejected);
      expect(consumed.reason, kReasonAlreadyConsumed);
      expect(consumed.seq, 7);

      // Output lineage: both inputs are ancestors, merge events recorded.
      final outputLineage =
          await endpoints.lot.lineage(sessionBuilder, bd(outputId));
      expect(outputLineage.ancestors.map((l) => l.lotId),
          [hexEncode(idA), hexEncode(idB)]);
      expect(outputLineage.descendants, isEmpty);
      expect(outputLineage.events.map((e) => e.eventType),
          ['created', 'created', 'merged', 'merged', 'merge_child']);
      final mergeChild = outputLineage.events.last;
      expect(mergeChild.lotId, hexEncode(outputId));
      expect(mergeChild.parentLotIds, [hexEncode(idA), hexEncode(idB)]);
      expect(mergeChild.weightG, 4020);

      // Incompatible materials.
      final idC = alice.lotCreateId(material: 1, weightG: 1000, ts: 1795000002);
      expect(
          (await submit(alice.lotCreate(
                  material: 1, weightG: 1000, ts: 1795000002)))
              .seq,
          8);
      final idD = alice.lotCreateId(material: 2, weightG: 1000, ts: 1795000003);
      expect(
          (await submit(alice.lotCreate(
                  material: 2, weightG: 1000, ts: 1795000003)))
              .seq,
          9);
      final incompatible =
          await submit(alice.merge(2000, [idC, idD], ts: 1795000394));
      expect(incompatible.status, kStatusRejected);
      expect(incompatible.reason, kReasonIncompatibleMaterial);
      expect(incompatible.seq, 10);

      // Non-positive output weight.
      final idE = alice.lotCreateId(material: 1, weightG: 500, ts: 1795000004);
      expect(
          (await submit(alice.lotCreate(
                  material: 1, weightG: 500, ts: 1795000004)))
              .seq,
          11);
      final zeroOutput =
          await submit(alice.merge(0, [idC, idE], ts: 1795000393));
      expect(zeroOutput.status, kStatusRejected);
      expect(zeroOutput.reason, kReasonInvalidWeight);
      expect(zeroOutput.seq, 12);

      // Input in transit is not held by the sender.
      final idF = alice.lotCreateId(material: 3, weightG: 1000, ts: 1795000005);
      expect(
          (await submit(alice.lotCreate(
                  material: 3, weightG: 1000, ts: 1795000005)))
              .seq,
          13);
      final idG = alice.lotCreateId(material: 3, weightG: 500, ts: 1795000006);
      expect(
          (await submit(alice.lotCreate(
                  material: 3, weightG: 500, ts: 1795000006)))
              .seq,
          14);
      expect((await submit(alice.handover(idF, bob.actorId))).seq, 15);
      final inTransit =
          await submit(alice.merge(1500, [idF, idG], ts: 1795000392));
      expect(inTransit.status, kStatusRejected);
      expect(inTransit.reason, kReasonLotNotHeld);
      expect(inTransit.seq, 16);

      // Missing input -> pending with the missing lot as dependency.
      final missingId = Uint8List.fromList(List.generate(12, (i) => 0x80 + i));
      final pending = await submit(alice.merge(1500, [idC, missingId], ts: 1795000391));
      expect(pending.status, kStatusPending);
      expect(pending.reason, kReasonDependencyMissing);
      expect(pending.seq, 17);
      final storedPending =
          await endpoints.ledger.getReceipt(sessionBuilder, bdHex(pending.msgId));
      expect(storedPending!.status, kStatusPending);
      expect(storedPending.seq, 17);
    });

    test('LOT_PROCESS validates process/outputs/yield, consumes input and '
        'creates outputs inheriting condition', () async {
      final alice = await register(TestActor.fromSeed(100), 'generator');
      final bob = await register(TestActor.fromSeed(101), 'processor');

      final inputId = alice.lotCreateId(weightG: 10000);
      expect((await submit(alice.lotCreate(weightG: 10000))).seq, 1);

      LotProcessOutput out({int material = 0, int grade = 1, int bps = 250, int w = 5000}) =>
          LotProcessOutput(
              material: material, grade: grade, contaminationBps: bps, weightG: w);

      Future<Receipt> proc(
        TestActor actor,
        int process,
        List<LotProcessOutput> outputs,
        int ts,
      ) =>
          submit(actor.process(process, inputId, outputs, ts: ts));

      final notOwner = await proc(bob, 1, [out()], 1795000501);
      expect(notOwner.status, kStatusRejected);
      expect(notOwner.reason, kReasonNotOwner);
      expect(notOwner.seq, 2);

      final invalidProcess = await proc(alice, 0, [out()], 1795000502);
      expect(invalidProcess.status, kStatusRejected);
      expect(invalidProcess.reason, kReasonInvalidProcess);
      expect(invalidProcess.seq, 3);

      final badMaterial = await proc(alice, 1, [out(material: 9)], 1795000503);
      expect(badMaterial.status, kStatusRejected);
      expect(badMaterial.reason, kReasonInvalidMaterial);
      expect(badMaterial.seq, 4);

      final badGrade = await proc(alice, 1, [out(grade: 5)], 1795000504);
      expect(badGrade.status, kStatusRejected);
      expect(badGrade.reason, kReasonInvalidGrade);
      expect(badGrade.seq, 5);

      final badContamination =
          await proc(alice, 1, [out(bps: 10001)], 1795000505);
      expect(badContamination.status, kStatusRejected);
      expect(badContamination.reason, kReasonInvalidContamination);
      expect(badContamination.seq, 6);

      final gradeMismatch = await proc(alice, 1, [out(bps: 2000)], 1795000506);
      expect(gradeMismatch.status, kStatusRejected);
      expect(gradeMismatch.reason, kReasonGradeMismatch);
      expect(gradeMismatch.seq, 7);

      final badWeight = await proc(alice, 1, [out(w: 0)], 1795000507);
      expect(badWeight.status, kStatusRejected);
      expect(badWeight.reason, kReasonInvalidWeight);
      expect(badWeight.seq, 8);

      // sort (process 1) yields 9500 bps -> max 9500 g from 10000 g.
      final yieldExceeded = await proc(
        alice,
        1,
        [out(w: 9000), out(w: 501)],
        1795000508,
      );
      expect(yieldExceeded.status, kStatusRejected);
      expect(yieldExceeded.reason, kReasonYieldExceeded);
      expect(yieldExceeded.seq, 9);

      // Handover puts the lot in transit; alice still owns it but does not
      // hold it.
      expect((await submit(alice.handover(inputId, bob.actorId))).seq, 10);
      final inTransit = await proc(alice, 1, [out()], 1795000509);
      expect(inTransit.status, kStatusRejected);
      expect(inTransit.reason, kReasonLotNotHeld);
      expect(inTransit.seq, 11);

      // Bob receives, then alice is no longer the owner.
      expect((await submit(bob.receive(inputId))).seq, 12);
      final formerOwner = await proc(alice, 1, [out()], 1795000510);
      expect(formerOwner.status, kStatusRejected);
      expect(formerOwner.reason, kReasonNotOwner);
      expect(formerOwner.seq, 13);

      // Bob processes at exactly the yield limit (9500 g).
      const outputs = [
        LotProcessOutput(
            material: 0, grade: 1, contaminationBps: 250, weightG: 5000),
        LotProcessOutput(
            material: 2, grade: 2, contaminationBps: 1000, weightG: 4500),
      ];
      final procMsgId = bob.idOf(
        type: kTypeLotProcess,
        ts: 1795000500,
        body: lotProcessBody(
          process: 1,
          inputLotId: inputId,
          outputs: outputs,
        ),
      );
      final accepted = await proc(bob, 1, outputs, 1795000500);
      expect(accepted.status, kStatusAccepted);
      expect(accepted.reason, kReasonNone);
      expect(accepted.seq, 14);

      final input = (await endpoints.lot.getLot(sessionBuilder, bd(inputId)))!;
      expect(input.status, 'consumed');
      final out0 = childLotId('process', procMsgId, 0);
      final out1 = childLotId('process', procMsgId, 1);
      final lot0 = (await endpoints.lot.getLot(sessionBuilder, bd(out0)))!;
      final lot1 = (await endpoints.lot.getLot(sessionBuilder, bd(out1)))!;
      // Condition is inherited from the consumed input (0 in this case).
      expect(lot0.condition, input.condition);
      expect(lot0.material, 0);
      expect(lot0.grade, 1);
      expect(lot0.contaminationBps, 250);
      expect(lot0.weightG, 5000);
      expect(lot0.ownerId, hexEncode(bob.actorId));
      expect(lot0.status, 'held');
      expect(lot0.originMsgId, hexEncode(procMsgId));
      expect(lot1.condition, input.condition);
      expect(lot1.material, 2);
      expect(lot1.grade, 2);
      expect(lot1.contaminationBps, 1000);
      expect(lot1.weightG, 4500);
      expect(lot1.ownerId, hexEncode(bob.actorId));
      expect(lot1.status, 'held');

      final inputLineage =
          await endpoints.lot.lineage(sessionBuilder, bd(inputId));
      expect(inputLineage.descendants.map((l) => l.lotId),
          [hexEncode(out0), hexEncode(out1)]);
      expect(inputLineage.events.map((e) => '${e.eventType}:${e.seq}'), [
        'created:1',
        'handover:10',
        'received:12',
        'processed:14',
        'process_child:14',
        'process_child:14',
      ]);
      final processedEvent = inputLineage.events[3];
      expect(processedEvent.lotId, hexEncode(inputId));
      expect(processedEvent.childLotIds, [hexEncode(out0), hexEncode(out1)]);
      expect(processedEvent.weightG, 10000);
      expect(inputLineage.events[4].parentLotIds, [hexEncode(inputId)]);
      expect(inputLineage.events[4].weightG, 5000);
      expect(inputLineage.events[5].weightG, 4500);

      // Processing a consumed input again is rejected.
      final consumed = await proc(bob, 1, [out(w: 100)], 1795000511);
      expect(consumed.status, kStatusRejected);
      expect(consumed.reason, kReasonAlreadyConsumed);
      expect(consumed.seq, 15);

      // Missing input -> pending.
      final missingId = Uint8List.fromList(List.generate(12, (i) => 0x90 + i));
      final pending = await submit(
        bob.process(
          1,
          missingId,
          [out(w: 100)],
          ts: 1795000512,
        ),
      );
      expect(pending.status, kStatusPending);
      expect(pending.reason, kReasonDependencyMissing);
      expect(pending.seq, 16);
    });

    test('full lineage: split -> process -> merge links every lot', () async {
      final alice = await register(TestActor.fromSeed(110), 'generator');

      // 1. Root lot.
      final rootId = alice.lotCreateId(condition: 1, weightG: 1000);
      expect((await submit(alice.lotCreate(condition: 1, weightG: 1000))).seq, 1);

      // 2. Split root 1000 g -> 600 g + 400 g.
      const splitWeights = [600, 400];
      final splitMsgId = alice.idOf(
        type: kTypeLotSplit,
        ts: 1795000300,
        body: lotSplitBody(parentLotId: rootId, childWeightsG: splitWeights),
      );
      expect((await submit(alice.split(rootId, splitWeights, ts: 1795000300))).seq, 2);
      final c0 = childLotId('split', splitMsgId, 0);
      final c1 = childLotId('split', splitMsgId, 1);

      // 3. Process c0 (600 g) with sort (9500 bps) -> 570 g output.
      const procOutputs = [
        LotProcessOutput(
            material: 0, grade: 1, contaminationBps: 250, weightG: 570),
      ];
      final procMsgId = alice.idOf(
        type: kTypeLotProcess,
        ts: 1795000500,
        body: lotProcessBody(
          process: 1,
          inputLotId: c0,
          outputs: procOutputs,
        ),
      );
      final procReceipt =
          await submit(alice.process(1, c0, procOutputs, ts: 1795000500));
      expect(procReceipt.status, kStatusAccepted);
      expect(procReceipt.seq, 3);
      final out0 = childLotId('process', procMsgId, 0);

      // 4. Merge processed 570 g with the 400 g sibling -> 970 g.
      final mergeMsgId = alice.idOf(
        type: kTypeLotMerge,
        ts: 1795000400,
        body: lotMergeBody(outputWeightG: 970, inputLotIds: [out0, c1]),
      );
      final mergeReceipt =
          await submit(alice.merge(970, [out0, c1], ts: 1795000400));
      expect(mergeReceipt.status, kStatusAccepted);
      expect(mergeReceipt.seq, 4);
      final finalOut = childLotId('merge', mergeMsgId, 0);

      final finalLot =
          (await endpoints.lot.getLot(sessionBuilder, bd(finalOut)))!;
      expect(finalLot.lotId, hexEncode(finalOut));
      expect(finalLot.material, 0);
      expect(finalLot.condition, 1);
      expect(finalLot.contaminationBps, 250);
      expect(finalLot.grade, 1);
      expect(finalLot.weightG, 970);
      expect(finalLot.ownerId, hexEncode(alice.actorId));
      expect(finalLot.status, 'held');
      expect(finalLot.originMsgId, hexEncode(mergeMsgId));

      // Only the final output remains held; all intermediate lots are consumed.
      final held = await endpoints.lot.lotsHeldBy(sessionBuilder, alice.actorIdData);
      expect(held.map((l) => l.lotId), [hexEncode(finalOut)]);
      for (final consumed in [rootId, c0, c1, out0]) {
        final lot = (await endpoints.lot.getLot(sessionBuilder, bd(consumed)))!;
        expect(lot.status, 'consumed', reason: hexEncode(consumed));
      }

      // Root lineage: all descendants and every event in sequence order.
      final rootLineage = await endpoints.lot.lineage(sessionBuilder, bd(rootId));
      expect(rootLineage.ancestors, isEmpty);
      expect(rootLineage.descendants.map((l) => l.lotId), [
        hexEncode(c0),
        hexEncode(c1),
        hexEncode(out0),
        hexEncode(finalOut),
      ]);
      expect(rootLineage.events.map((e) => e.eventType), [
        'created',
        'split',
        'split_child',
        'split_child',
        'processed',
        'process_child',
        'merged',
        'merged',
        'merge_child',
      ]);
      expect(rootLineage.events.map((e) => e.seq), [1, 2, 2, 2, 3, 3, 4, 4, 4]);
      expect(rootLineage.events.map((e) => e.msgId), [
        hexEncode(rootId),
        hexEncode(splitMsgId),
        hexEncode(splitMsgId),
        hexEncode(splitMsgId),
        hexEncode(procMsgId),
        hexEncode(procMsgId),
        hexEncode(mergeMsgId),
        hexEncode(mergeMsgId),
        hexEncode(mergeMsgId),
      ]);
      for (final event in rootLineage.events) {
        expect(event.actorId, hexEncode(alice.actorId));
      }

      // Final output lineage: all intermediate lots are ancestors.
      final finalLineage =
          await endpoints.lot.lineage(sessionBuilder, bd(finalOut));
      expect(finalLineage.ancestors.map((l) => l.lotId), [
        hexEncode(rootId),
        hexEncode(c0),
        hexEncode(c1),
        hexEncode(out0),
      ]);
      expect(finalLineage.descendants, isEmpty);
      expect(finalLineage.events.length, 9);

      // Mid-chain sibling c1: ancestor root, descendant final output, and only
      // the events attached to those lots.
      final c1Lineage = await endpoints.lot.lineage(sessionBuilder, bd(c1));
      expect(c1Lineage.ancestors.map((l) => l.lotId), [hexEncode(rootId)]);
      expect(c1Lineage.descendants.map((l) => l.lotId), [hexEncode(finalOut)]);
      expect(c1Lineage.events.map((e) => '${e.eventType}:${e.seq}'), [
        'created:1',
        'split:2',
        'split_child:2',
        'merged:4',
        'merge_child:4',
      ]);

      // Ledger entries match the operations.
      final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 10);
      expect(page.entries.map((e) => e.seq), [1, 2, 3, 4]);
      expect(page.entries.map((e) => e.type), [
        kTypeLotCreate,
        kTypeLotSplit,
        kTypeLotProcess,
        kTypeLotMerge,
      ]);
      expect(page.entries.every((e) => e.status == 'accepted'), isTrue);

      // Unknown lots/actors behave as documented.
      final unknownLot = Uint8List.fromList(List.generate(12, (i) => 0xA0 + i));
      expect(await endpoints.lot.getLot(sessionBuilder, bd(unknownLot)), isNull);
      await expectLater(
        endpoints.lot.lineage(sessionBuilder, bd(unknownLot)),
        throwsA(isA<LedgerException>()
            .having((e) => e.code, 'code', 'lot_not_found')),
      );
      final unknownActor = Uint8List.fromList(List.generate(8, (i) => 0xB0 + i));
      expect(
          await endpoints.lot.lotsHeldBy(sessionBuilder, bd(unknownActor)),
          isEmpty);
    });
  });
}
