import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:test/test.dart';

import '../support/test_support.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Credits: mint-once and vesting', (session, endpoints) {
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

    test('mint requires a processed lot owned by the signer', () async {
      final ids = IdGen();
      final unprocessedLotId = ids.next();
      await createLot(
        session,
        endpoints,
        processor,
        lotId: unprocessedLotId,
        grams: 1000,
      );

      final result = await submitRejected(
        session,
        endpoints,
        CreditMintMessage(
          actorId: processor.actorId,
          lotId: unprocessedLotId,
          grams: 1000,
          vestingStart: nowSeconds(),
          vestingDurationSecs: 0,
        ),
        processor,
        code: 'lot_not_processed',
      );
      expect(result.accepted, isFalse);
    });

    test('credits can be minted only once per processed lot', () async {
      final ids = IdGen();
      final lotId = ids.next();
      final processedLotId = ids.next();
      await createProcessedLot(
        session,
        endpoints,
        processor,
        lotId: lotId,
        processedLotId: processedLotId,
        grams: 1000,
        yieldBps: 10000,
      );

      final first = await submitAccepted(
        session,
        endpoints,
        CreditMintMessage(
          actorId: processor.actorId,
          lotId: processedLotId,
          grams: 600,
          vestingStart: nowSeconds(),
          vestingDurationSecs: 0,
        ),
        processor,
      );
      expect(first.notices, contains('CREDIT_MINTED'));

      final second = await submitRejected(
        session,
        endpoints,
        CreditMintMessage(
          actorId: processor.actorId,
          lotId: processedLotId,
          grams: 400,
          vestingStart: nowSeconds() + 1,
          vestingDurationSecs: 0,
        ),
        processor,
        code: 'already_minted',
      );
      expect(second.receipt, 'ERR already_minted');

      final balance = await endpoints.credit.balance(
        session,
        actorId: processor.actorId,
      );
      expect(balance.totalGrams, 600);
      final history = await endpoints.credit.history(
        session,
        actorId: processor.actorId,
      );
      expect(history.where((event) => event.type == 'MINT').length, 1);
    });

    test('mint cannot exceed the processed lot grams', () async {
      final ids = IdGen();
      final lotId = ids.next();
      final processedLotId = ids.next();
      await createProcessedLot(
        session,
        endpoints,
        processor,
        lotId: lotId,
        processedLotId: processedLotId,
        grams: 1000,
        yieldBps: 10000,
      );

      await submitRejected(
        session,
        endpoints,
        CreditMintMessage(
          actorId: processor.actorId,
          lotId: processedLotId,
          grams: 1001,
          vestingStart: nowSeconds(),
          vestingDurationSecs: 0,
        ),
        processor,
        code: 'mint_exceeds_lot',
      );
      final balance = await endpoints.credit.balance(
        session,
        actorId: processor.actorId,
      );
      expect(balance.totalGrams, 0);
    });

    test('linear vesting is computed by date and unvested credit is locked',
        () async {
      final ids = IdGen();
      final lotId = ids.next();
      final processedLotId = ids.next();
      await createProcessedLot(
        session,
        endpoints,
        processor,
        lotId: lotId,
        processedLotId: processedLotId,
        grams: 1000,
        yieldBps: 10000,
      );

      const start = 1000000;
      const duration = 1000;
      await submitAccepted(
        session,
        endpoints,
        CreditMintMessage(
          actorId: processor.actorId,
          lotId: processedLotId,
          grams: 1000,
          vestingStart: start,
          vestingDurationSecs: duration,
        ),
        processor,
      );

      Future<int> availableAt(int asOf) async {
        final view = await endpoints.credit.vesting(
          session,
          actorId: processor.actorId,
          asOf: asOf,
        );
        return view.availableGrams;
      }

      expect(await availableAt(start - 1), 0);
      expect(await availableAt(start), 0);
      expect(await availableAt(start + 1), 1);
      expect(await availableAt(start + 250), 250);
      expect(await availableAt(start + 500), 500);
      expect(await availableAt(start + 750), 750);
      expect(await availableAt(start + 999), 999);
      expect(await availableAt(start + duration), 1000);
      expect(await availableAt(start + duration + 5000), 1000);

      final before = await endpoints.credit.vesting(
        session,
        actorId: processor.actorId,
        asOf: start - 1,
      );
      expect(before.totalGrams, 1000);
      expect(before.unvestedGrams, 1000);
      expect(before.buckets, hasLength(1));
      expect(before.buckets.single.vestsAt, start + duration);
    });

    test('future-dated vesting cannot be transferred yet', () async {
      final ids = IdGen();
      final lotId = ids.next();
      final processedLotId = ids.next();
      await createProcessedLot(
        session,
        endpoints,
        processor,
        lotId: lotId,
        processedLotId: processedLotId,
        grams: 1000,
        yieldBps: 10000,
      );
      final now = nowSeconds();
      await submitAccepted(
        session,
        endpoints,
        CreditMintMessage(
          actorId: processor.actorId,
          lotId: processedLotId,
          grams: 1000,
          vestingStart: now + 3600,
          vestingDurationSecs: 3600,
        ),
        processor,
      );

      await submitRejected(
        session,
        endpoints,
        CreditTransferMessage(
          actorId: processor.actorId,
          toActorId: collector.actorId,
          grams: 1,
        ),
        processor,
        code: 'insufficient_vested_credit',
      );
      final balance = await endpoints.credit.balance(
        session,
        actorId: processor.actorId,
      );
      expect(balance.totalGrams, 1000);
      expect(balance.availableGrams, 0);
      expect(balance.unvestedGrams, 1000);
    });

    test('retired credits are burned and retire-then-transfer is rejected',
        () async {
      final ids = IdGen();
      final lotId = ids.next();
      final processedLotId = ids.next();
      await createProcessedLot(
        session,
        endpoints,
        processor,
        lotId: lotId,
        processedLotId: processedLotId,
        grams: 1000,
        yieldBps: 10000,
      );
      await submitAccepted(
        session,
        endpoints,
        CreditMintMessage(
          actorId: processor.actorId,
          lotId: processedLotId,
          grams: 1000,
          vestingStart: nowSeconds(),
          vestingDurationSecs: 0,
        ),
        processor,
      );

      final retire = await submitAccepted(
        session,
        endpoints,
        CreditRetireMessage(actorId: processor.actorId, grams: 600),
        processor,
      );
      expect(retire.notices, contains('CREDIT_RETIRED'));
      var balance = await endpoints.credit.balance(
        session,
        actorId: processor.actorId,
      );
      expect(balance.totalGrams, 400);
      expect(balance.availableGrams, 400);

      await submitRejected(
        session,
        endpoints,
        CreditTransferMessage(
          actorId: processor.actorId,
          toActorId: recycler.actorId,
          grams: 500,
        ),
        processor,
        code: 'insufficient_vested_credit',
      );

      final transfer = await submitAccepted(
        session,
        endpoints,
        CreditTransferMessage(
          actorId: processor.actorId,
          toActorId: recycler.actorId,
          grams: 400,
        ),
        processor,
      );
      expect(transfer.notices, contains('CREDIT_TRANSFERRED'));

      balance = await endpoints.credit.balance(
        session,
        actorId: processor.actorId,
      );
      expect(balance.totalGrams, 0);
      expect(balance.availableGrams, 0);
      final buyerBalance = await endpoints.credit.balance(
        session,
        actorId: recycler.actorId,
      );
      expect(buyerBalance.totalGrams, 400);
      expect(buyerBalance.availableGrams, 400);

      final processorHistory = await endpoints.credit.history(
        session,
        actorId: processor.actorId,
      );
      expect(
        processorHistory.map((event) => event.type).toSet(),
        {'MINT', 'RETIRE', 'TRANSFER_OUT'},
      );
      final recyclerHistory = await endpoints.credit.history(
        session,
        actorId: recycler.actorId,
      );
      expect(
        recyclerHistory.where((event) => event.type == 'TRANSFER_IN').length,
        1,
      );

      // Retired credits cannot be resurrected or transferred again.
      await submitRejected(
        session,
        endpoints,
        CreditTransferMessage(
          actorId: processor.actorId,
          toActorId: collector.actorId,
          grams: 1,
        ),
        processor,
        code: 'insufficient_vested_credit',
      );
    });
  });
}
