import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:circuloop_server/src/generated/protocol.dart' show NoticeView;
import 'package:test/test.dart';

import '../support/test_support.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Part A ledger sequencing, pending, receipts and lots', (
    session,
    endpoints,
  ) {
    final collector = actorFromSeed('collector', 1);
    final processor = actorFromSeed('processor', 33);
    final recycler = actorFromSeed('recycler', 65);

    setUp(() async {
      await registerActors(session, endpoints, [
        collector,
        processor,
        recycler,
      ]);
    });

    test('duplicate resubmit returns the original receipt and sequence',
        () async {
      final ids = IdGen();
      final lotId = ids.next();
      final signed = SignedMessage.sign(
        LotCreateMessage(
          actorId: collector.actorId,
          lotId: lotId,
          grams: 1200,
          materialCode: 1,
          grade: 2,
          contaminationBps: 25,
        ),
        collector.privateKeyHex,
      );

      final first = await endpoints.ledger.submit(
        session,
        ByteData.sublistView(signed.raw),
      );
      expect(first.accepted, isTrue);
      expect(first.duplicate, isFalse);
      expect(first.seq, 1);
      expect(first.status, 'ACCEPTED');
      expect(first.receipt, startsWith('OK LOT_CREATE'));

      final second = await endpoints.ledger.submit(
        session,
        ByteData.sublistView(signed.raw),
      );
      expect(second.accepted, isTrue);
      expect(second.duplicate, isTrue);
      expect(second.seq, first.seq);
      expect(second.receipt, first.receipt);
      expect(second.entityId, first.entityId);

      final receipt = await endpoints.ledger.getReceipt(
        session,
        msgId: signed.msgId,
      );
      expect(receipt, isNotNull);
      expect(receipt!.seq, first.seq);
      expect(receipt.status, 'ACCEPTED');
      expect(receipt.receipt, first.receipt);
      expect(
        P256Crypto.verifyBody(
          body: Uint8List.fromList(utf8.encode(receipt.payload)),
          signature: WireBytes.fromHex(receipt.signature),
          publicKeyHex: receipt.signerPublicKey,
        ),
        isTrue,
      );

      final checkpoint = await endpoints.ledger.latestCheckpoint(session);
      expect(checkpoint, isNotNull);
      expect(checkpoint!.seq, first.seq);

      final sync = await endpoints.ledger.syncSince(
        session,
        seq: 0,
        limit: 10,
      );
      expect(sync.entries, hasLength(1));
      expect(sync.entries.single.seq, first.seq);
      expect(sync.headSeq, first.seq);
      expect(sync.hasMore, isFalse);
    });

    test('out-of-order receive waits for lot and handover, then retries',
        () async {
      final ids = IdGen();
      final lotId = ids.next();
      final receiveSigned = SignedMessage.sign(
        LotReceiveMessage(
          actorId: processor.actorId,
          lotId: lotId,
          fromActorId: collector.actorId,
          grams: 3000,
        ),
        processor.privateKeyHex,
      );

      final pending = await endpoints.ledger.submit(
        session,
        ByteData.sublistView(receiveSigned.raw),
      );
      expect(pending.accepted, isTrue);
      expect(pending.status, 'PENDING');
      expect(pending.code, 'pending');
      expect(pending.seq, 0);
      expect(pending.receipt, startsWith('PENDING'));

      final duplicatePending = await endpoints.ledger.submit(
        session,
        ByteData.sublistView(receiveSigned.raw),
      );
      expect(duplicatePending.duplicate, isTrue);
      expect(duplicatePending.status, 'PENDING');
      expect(duplicatePending.receipt, pending.receipt);

      final create = await submitAccepted(
        session,
        endpoints,
        LotCreateMessage(
          actorId: collector.actorId,
          lotId: lotId,
          grams: 10000,
          materialCode: 1,
          grade: 2,
          contaminationBps: 20,
        ),
        collector,
      );
      expect(create.seq, 1);

      // Receive retried against the new lot but still needs the handover.
      var pendingReceipt = await endpoints.ledger.getReceipt(
        session,
        msgId: receiveSigned.msgId,
      );
      expect(pendingReceipt!.status, 'PENDING');

      final handover = await submitAccepted(
        session,
        endpoints,
        LotHandoverMessage(
          actorId: collector.actorId,
          lotId: lotId,
          toActorId: processor.actorId,
          grams: 4000,
        ),
        collector,
      );
      expect(handover.seq, 2);

      // The inline retry resolved the queued receive on the next sequence.
      pendingReceipt = await endpoints.ledger.getReceipt(
        session,
        msgId: receiveSigned.msgId,
      );
      expect(pendingReceipt!.status, 'ACCEPTED');
      expect(pendingReceipt.seq, 3);
      expect(pendingReceipt.entityId, isNotEmpty);
      expect(pendingReceipt.entityId, isNot(lotId));

      final receivedLot = await endpoints.lot.getLot(
        session,
        lotId: pendingReceipt.entityId,
      );
      expect(receivedLot, isNotNull);
      expect(receivedLot!.ownerActorId, processor.actorId);
      expect(receivedLot.grams, 3000);
      expect(receivedLot.status, 'HELD');

      final held = await endpoints.lot.lotsHeldBy(
        session,
        actorId: processor.actorId,
      );
      expect(held.map((lot) => lot.lotId), contains(pendingReceipt.entityId));
    });

    test('out-of-order handover before lot create is retried inline',
        () async {
      final ids = IdGen();
      final lotId = ids.next();
      final handoverMessage = LotHandoverMessage(
        actorId: collector.actorId,
        lotId: lotId,
        toActorId: processor.actorId,
        grams: 500,
      );
      final pending = await submitMessage(
        session,
        endpoints,
        handoverMessage,
        collector,
      );
      expect(pending.status, 'PENDING');
      expect(pending.seq, 0);

      final create = await submitAccepted(
        session,
        endpoints,
        LotCreateMessage(
          actorId: collector.actorId,
          lotId: lotId,
          grams: 1000,
          materialCode: 1,
          grade: 2,
          contaminationBps: 0,
        ),
        collector,
      );
      expect(create.seq, 1);

      final signed = SignedMessage.sign(
        handoverMessage,
        collector.privateKeyHex,
      );
      final receipt = await endpoints.ledger.getReceipt(
        session,
        msgId: signed.msgId,
      );
      expect(receipt, isNotNull);
      expect(receipt!.status, 'ACCEPTED');
      expect(receipt.seq, 2);
    });

    test('pending messages exhaust retries and fail with dependency_timeout',
        () async {
      final ids = IdGen();
      final lotId = ids.next();
      final signed = SignedMessage.sign(
        LotHandoverMessage(
          actorId: collector.actorId,
          lotId: lotId,
          toActorId: processor.actorId,
          grams: 100,
        ),
        collector.privateKeyHex,
      );
      final pending = await endpoints.ledger.submit(
        session,
        ByteData.sublistView(signed.raw),
      );
      expect(pending.status, 'PENDING');

      for (var attempt = 0; attempt < 5; attempt++) {
        await endpoints.futureCalls.pendingMessageRetry.retryPending(
          session,
          signed.msgId,
        );
      }
      final failed = await endpoints.ledger.getReceipt(
        session,
        msgId: signed.msgId,
      );
      expect(failed, isNotNull);
      expect(failed!.status, 'FAILED');
      expect(failed.receipt, 'ERR dependency_timeout');
    });

    test('batch submit enforces the hard cap and processes valid batches',
        () async {
      final tooLarge = await endpoints.ledger.submitBatch(
        session,
        List<ByteData>.generate(101, (_) => ByteData(1)),
      );
      expect(tooLarge.error, 'batch_too_large');
      expect(tooLarge.results, isEmpty);

      final ids = IdGen();
      final messages = <SignedMessage>[
        for (var i = 0; i < 3; i++)
          SignedMessage.sign(
            LotCreateMessage(
              actorId: collector.actorId,
              lotId: ids.next(),
              grams: 100 + i,
              materialCode: 1,
              grade: 2,
              contaminationBps: 0,
            ),
            collector.privateKeyHex,
          ),
      ];
      final batch = await endpoints.ledger.submitBatch(
        session,
        [for (final signed in messages) ByteData.sublistView(signed.raw)],
      );
      expect(batch.error, isNull);
      expect(batch.acceptedCount, 3);
      expect(batch.rejectedCount, 0);
      expect(batch.headSeq, 3);
      expect(batch.results.map((r) => r.seq).toList(), [1, 2, 3]);

      final duplicateBatch = await endpoints.ledger.submitBatch(
        session,
        [
          for (final signed in messages.take(2))
            ByteData.sublistView(signed.raw),
        ],
      );
      expect(duplicateBatch.duplicateCount, 2);
      expect(duplicateBatch.acceptedCount, 0);
      expect(duplicateBatch.headSeq, 3);
    });

    test('split -> process -> merge builds full lot lineage and events',
        () async {
      final ids = IdGen();
      final rootId = ids.next();
      final leftId = ids.next();
      final rightId = ids.next();
      final processedId = ids.next();
      final mergedId = ids.next();

      await createLot(
        session,
        endpoints,
        collector,
        lotId: rootId,
        grams: 10000,
      );
      await submitAccepted(
        session,
        endpoints,
        LotSplitMessage(
          actorId: collector.actorId,
          lotId: rootId,
          childLotId: leftId,
          grams: 4000,
        ),
        collector,
      );
      await submitAccepted(
        session,
        endpoints,
        LotSplitMessage(
          actorId: collector.actorId,
          lotId: rootId,
          childLotId: rightId,
          grams: 3000,
        ),
        collector,
      );
      await submitAccepted(
        session,
        endpoints,
        LotProcessMessage(
          actorId: collector.actorId,
          inputLotId: leftId,
          outputLotId: processedId,
          inputGrams: 4000,
          outputGrams: 3200,
          yieldBps: 8000,
        ),
        collector,
      );
      await submitAccepted(
        session,
        endpoints,
        LotMergeMessage(
          actorId: collector.actorId,
          outputLotId: mergedId,
          parent1LotId: processedId,
          parent2LotId: rightId,
          grams: 6200,
        ),
        collector,
      );

      final merged = await endpoints.lot.getLot(session, lotId: mergedId);
      expect(merged, isNotNull);
      expect(merged!.grams, 6200);
      expect(merged.ownerActorId, collector.actorId);

      final lineage = await endpoints.lot.lineage(session, lotId: mergedId);
      expect(lineage, isNotNull);
      expect(lineage!.rootLotId, rootId);
      expect(
        lineage.ancestors,
        containsAll([rootId, leftId, rightId, processedId]),
      );
      expect(
        lineage.lots.map((lot) => lot.lotId),
        containsAll([rootId, leftId, rightId, processedId, mergedId]),
      );
      expect(
        lineage.events.map((event) => event.eventType),
        containsAll([
          'LOT_CREATED',
          'LOT_SPLIT',
          'LOT_PROCESSED',
          'LOT_MERGED',
        ]),
      );
      expect(lineage.events.every((event) => event.seq > 0), isTrue);

      final held = await endpoints.lot.lotsHeldBy(
        session,
        actorId: collector.actorId,
      );
      expect(held.map((lot) => lot.lotId), containsAll([rootId, mergedId]));
      expect(held.map((lot) => lot.lotId), isNot(contains(leftId)));
      expect(held.map((lot) => lot.lotId), isNot(contains(processedId)));
    });

    test('mass-balance rejection paths leave ledger head unchanged',
        () async {
      final ids = IdGen();
      final lotId = ids.next();
      final secondLotId = ids.next();
      await createLot(
        session,
        endpoints,
        collector,
        lotId: lotId,
        grams: 1000,
      );
      await createLot(
        session,
        endpoints,
        collector,
        lotId: secondLotId,
        grams: 1000,
      );

      await submitRejected(
        session,
        endpoints,
        LotHandoverMessage(
          actorId: collector.actorId,
          lotId: lotId,
          toActorId: processor.actorId,
          grams: 1001,
        ),
        collector,
        code: 'insufficient_available_grams',
      );
      await submitRejected(
        session,
        endpoints,
        LotSplitMessage(
          actorId: collector.actorId,
          lotId: lotId,
          childLotId: ids.next(),
          grams: 1001,
        ),
        collector,
        code: 'insufficient_available_grams',
      );
      await submitRejected(
        session,
        endpoints,
        LotProcessMessage(
          actorId: collector.actorId,
          inputLotId: lotId,
          outputLotId: ids.next(),
          inputGrams: 500,
          outputGrams: 500,
          yieldBps: 8000,
        ),
        collector,
        code: 'yield_mismatch',
      );

      await submitAccepted(
        session,
        endpoints,
        LotHandoverMessage(
          actorId: collector.actorId,
          lotId: lotId,
          toActorId: processor.actorId,
          grams: 600,
        ),
        collector,
      );
      await submitRejected(
        session,
        endpoints,
        LotReceiveMessage(
          actorId: processor.actorId,
          lotId: lotId,
          fromActorId: collector.actorId,
          grams: 601,
        ),
        processor,
        code: 'received_exceeds_handover',
      );

      final headBefore = await endpoints.ledger.latestCheckpoint(session);
      await submitRejected(
        session,
        endpoints,
        LotMergeMessage(
          actorId: processor.actorId,
          outputLotId: ids.next(),
          parent1LotId: lotId,
          parent2LotId: secondLotId,
          grams: 1000,
        ),
        processor,
        code: 'not_lot_owner',
      );
      final headAfter = await endpoints.ledger.latestCheckpoint(session);
      expect(headAfter!.seq, headBefore!.seq);
      expect(headAfter.seq, 3);
    });

    test('registered actor exposes role/status and notice stream is signed',
        () async {
      final newActor = actorFromSeed('shop', 97);
      final actor = await endpoints.actor.register(
        session,
        publicKeyHex: newActor.publicKeyHex,
        role: 'shop',
        displayName: 'Corner shop',
      );
      expect(actor.actorId, newActor.actorId);
      expect(actor.role, 'shop');
      expect(actor.status, 'ACTIVE');

      final created = await submitAccepted(
        session,
        endpoints,
        LotCreateMessage(
          actorId: newActor.actorId,
          lotId: IdGen().next(),
          grams: 500,
          materialCode: 1,
          grade: 2,
          contaminationBps: 0,
        ),
        newActor,
      );
      expect(created.notices, contains('LOT_CREATED'));

      final firstNotice = Completer<NoticeView>();
      late StreamSubscription<NoticeView> subscription;
      subscription = endpoints.actor
          .watchNotices(session, actorId: newActor.actorId)
          .listen(
            (notice) {
              if (!firstNotice.isCompleted) {
                firstNotice.complete(notice);
                unawaited(subscription.cancel());
              }
            },
            onError: firstNotice.completeError,
          );
      final notice = await firstNotice.future.timeout(
        const Duration(seconds: 5),
      );
      expect(notice.actorId, newActor.actorId);
      expect(notice.type, 'LOT_CREATED');
      expect(notice.seq, created.seq);
      expect(
        P256Crypto.verifyBody(
          body: Uint8List.fromList(utf8.encode(notice.payload)),
          signature: WireBytes.fromHex(notice.signature),
          publicKeyHex: notice.signerPublicKey,
        ),
        isTrue,
      );
    });
  });

  withServerpod(
    'Part A concurrent ledger sequencing',
    (session, endpoints) {
      final collector = actorFromSeed('collector', 1);

      setUp(() async {
        await registerActors(session, endpoints, [collector]);
      });

      test('50 concurrent submits produce unique gapless sequences', () async {
        const count = 50;
        final messages = <SignedMessage>[];
        for (var i = 0; i < count; i++) {
          final lotId = (i + 1).toRadixString(16).padLeft(24, '0');
          messages.add(
            SignedMessage.sign(
              LotCreateMessage(
                actorId: collector.actorId,
                lotId: lotId,
                grams: 100 + i,
                materialCode: 1,
                grade: 2,
                contaminationBps: 0,
              ),
              collector.privateKeyHex,
            ),
          );
        }

        final results = await Future.wait([
          for (final signed in messages)
            endpoints.ledger.submit(
              session,
              ByteData.sublistView(signed.raw),
            ),
        ]);

        expect(results.every((result) => result.accepted), isTrue);
        final seqs = results.map((result) => result.seq).toList()..sort();
        expect(seqs, List<int>.generate(count, (i) => i + 1));
        expect(
          results.every((result) => !result.duplicate),
          isTrue,
        );

        final sync = await endpoints.ledger.syncSince(
          session,
          seq: 0,
          limit: 100,
        );
        expect(sync.entries, hasLength(count));
        expect(
          sync.entries.map((entry) => entry.seq).toList(),
          List<int>.generate(count, (i) => i + 1),
        );
        expect(sync.headSeq, count);
        expect(sync.checkpoint, isNotNull);
        expect(sync.checkpoint!.seq, count);
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
