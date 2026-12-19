import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:test/test.dart';

import '../support/test_support.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Part B disputes and settlement atomicity', (
    session,
    endpoints,
  ) {
    final arbiter = actorFromSeed('arbiter', 101);
    final collector = actorFromSeed('collector', 1);
    final processor = actorFromSeed('processor', 33);
    final recycler = actorFromSeed('recycler', 65);

    setUp(() async {
      await registerActors(session, endpoints, [
        collector,
        processor,
        recycler,
        arbiter,
      ]);
    });

    test(
      'delivery variance up to 200 bps settles; >200 bps opens a dispute',
      () async {
        final ids = IdGen();
        final lotId = ids.next();
        final listingId = ids.next();
        final settledOrderId = ids.next();
        final disputedOrderId = ids.next();
        final expires = nowSeconds() + 3600;

        await createLot(
          session,
          endpoints,
          collector,
          lotId: lotId,
          grams: 4000,
        );
        await createListing(
          session,
          endpoints,
          collector,
          listingId: listingId,
          lotId: lotId,
          quantityGrams: 4000,
          pricePerKgPaise: 2500,
          expiresAt: expires,
        );
        await placeOrder(
          session,
          endpoints,
          processor,
          orderId: settledOrderId,
          listingId: listingId,
          quantityGrams: 2000,
          maxPricePerKgPaise: 2600,
          expiresAt: expires,
        );
        await placeOrder(
          session,
          endpoints,
          recycler,
          orderId: disputedOrderId,
          listingId: listingId,
          quantityGrams: 2000,
          maxPricePerKgPaise: 2600,
          expiresAt: expires,
        );

        await handoverLot(
          session,
          endpoints,
          collector,
          lotId: lotId,
          to: processor,
          grams: 2000,
        );
        await handoverLot(
          session,
          endpoints,
          collector,
          lotId: lotId,
          to: recycler,
          grams: 2000,
        );
        expect(
          (await endpoints.market.order(
            session,
            orderId: settledOrderId,
          ))!.status,
          'IN_TRANSIT',
        );
        expect(
          (await endpoints.market.order(
            session,
            orderId: disputedOrderId,
          ))!.status,
          'IN_TRANSIT',
        );

        // Exactly 2% short (40g of 2000g) is within tolerance and settles.
        final withinTolerance = await submitAccepted(
          session,
          endpoints,
          LotReceiveMessage(
            actorId: processor.actorId,
            lotId: lotId,
            fromActorId: collector.actorId,
            grams: 1960,
            orderId: settledOrderId,
          ),
          processor,
        );
        expect(withinTolerance.entityId, settledOrderId);
        expect(withinTolerance.notices, contains('SETTLEMENT_COMPLETED'));
        final settledOrder = await endpoints.market.order(
          session,
          orderId: settledOrderId,
        );
        expect(settledOrder!.status, 'SETTLED');
        expect(settledOrder.settlementId, isNotNull);
        expect(settledOrder.disputeId, isNull);
        final settledSettlement = await endpoints.market.settlementForOrder(
          session,
          orderId: settledOrderId,
        );
        expect(settledSettlement!.status, 'SETTLED');
        expect(settledSettlement.quantityGrams, 1960);
        expect(settledSettlement.sellerPayablePaise, 4900);
        expect(settledSettlement.buyerRefundPaise, 100);
        expect(
          await endpoints.dispute.list(session, orderId: settledOrderId),
          isEmpty,
        );

        // 41g of 2000g is 205 bps: strictly above tolerance, auto-dispute.
        final beyondTolerance = await submitAccepted(
          session,
          endpoints,
          LotReceiveMessage(
            actorId: recycler.actorId,
            lotId: lotId,
            fromActorId: collector.actorId,
            grams: 1959,
            orderId: disputedOrderId,
          ),
          recycler,
        );
        expect(beyondTolerance.entityId, disputedOrderId);
        expect(beyondTolerance.notices, contains('DISPUTE_OPENED'));
        expect(beyondTolerance.notices, isNot(contains('SETTLEMENT_COMPLETED')));

        final disputedOrder = await endpoints.market.order(
          session,
          orderId: disputedOrderId,
        );
        expect(disputedOrder!.status, 'DISPUTED');
        expect(disputedOrder.disputeId, isNotNull);
        expect(disputedOrder.settlementId, isNull);
        expect(
          await endpoints.market.settlementForOrder(
            session,
            orderId: disputedOrderId,
          ),
          isNull,
        );

        final disputes = await endpoints.dispute.list(
          session,
          orderId: disputedOrderId,
        );
        expect(disputes, hasLength(1));
        final dispute = disputes.single;
        expect(dispute.disputeId, disputedOrder.disputeId);
        expect(dispute.status, 'OPEN');
        expect(dispute.autoOpened, isTrue);
        expect(dispute.reasonCode, 1);
        expect(dispute.claimedGrams, 41);
        expect(dispute.receivedGrams, 1959);
        expect(dispute.openedByActorId, recycler.actorId);
        expect(dispute.awardBuyerGrams, isNull);
        expect(dispute.awardSellerGrams, isNull);

        var listing = await endpoints.market.listing(
          session,
          listingId: listingId,
        );
        expect(listing!.soldGrams, 1960);
        expect(listing.reservedGrams, 2000);
        expect(listing.status, 'ACTIVE');

        final lot = await endpoints.market.lot(session, lotId: lotId);
        expect(lot!.grams, 2000);
        expect(lot.reservedGrams, 2000);
        expect(lot.inTransitGrams, 2000);

        final priceTable = await endpoints.market.priceTable(
          session,
          materialCode: 1,
        );
        expect(priceTable, isNotNull);
        expect(priceTable!.sampleCount, 1);
        expect(priceTable.medianPricePerKgPaise, 2500);

        final sellerRep = await endpoints.reputation.score(
          session,
          actorId: collector.actorId,
        );
        final buyerRep = await endpoints.reputation.score(
          session,
          actorId: processor.actorId,
        );
        expect(sellerRep.completedOrders, 1);
        expect(sellerRep.score, 510);
        expect(buyerRep.completedOrders, 1);
        expect(buyerRep.score, 510);
      },
    );

    test('explicit dispute validation, arbiter resolution and awards',
        () async {
      final ids = IdGen();
      final lotId = ids.next();
      final listingId = ids.next();
      final orderId = ids.next();
      final disputeId = ids.next();
      final expires = nowSeconds() + 3600;

      await createLot(
        session,
        endpoints,
        collector,
        lotId: lotId,
        grams: 1000,
      );
      await createListing(
        session,
        endpoints,
        collector,
        listingId: listingId,
        lotId: lotId,
        quantityGrams: 1000,
        pricePerKgPaise: 2500,
        expiresAt: expires,
      );
      await placeOrder(
        session,
        endpoints,
        processor,
        orderId: orderId,
        listingId: listingId,
        quantityGrams: 1000,
        maxPricePerKgPaise: 3000,
        expiresAt: expires,
      );

      const evidence = '00112233445566778899aabbccddeeff';
      await submitRejected(
        session,
        endpoints,
        DisputeMessage(
          actorId: recycler.actorId,
          disputeId: disputeId,
          orderId: orderId,
          reasonCode: 1,
          claimedGrams: 100,
          evidenceHash: evidence,
        ),
        recycler,
        code: 'not_order_party',
      );
      await submitRejected(
        session,
        endpoints,
        DisputeMessage(
          actorId: processor.actorId,
          disputeId: disputeId,
          orderId: orderId,
          reasonCode: 9,
          claimedGrams: 100,
          evidenceHash: evidence,
        ),
        processor,
        code: 'bad_reason_code',
      );
      await submitRejected(
        session,
        endpoints,
        DisputeMessage(
          actorId: processor.actorId,
          disputeId: disputeId,
          orderId: orderId,
          reasonCode: 2,
          claimedGrams: 1001,
          evidenceHash: evidence,
        ),
        processor,
        code: 'claimed_exceeds_order',
      );

      final opened = await submitAccepted(
        session,
        endpoints,
        DisputeMessage(
          actorId: processor.actorId,
          disputeId: disputeId,
          orderId: orderId,
          reasonCode: 2,
          claimedGrams: 400,
          evidenceHash: evidence,
        ),
        processor,
      );
      expect(opened.entityId, disputeId);
      expect(opened.notices, contains('DISPUTE_OPENED'));
      var order = await endpoints.market.order(session, orderId: orderId);
      expect(order!.status, 'DISPUTED');
      expect(order.disputeId, disputeId);
      var dispute = await endpoints.dispute.get(
        session,
        disputeId: disputeId,
      );
      expect(dispute!.status, 'OPEN');
      expect(dispute.autoOpened, isFalse);
      expect(dispute.openedByActorId, processor.actorId);
      expect(dispute.reasonCode, 2);
      expect(dispute.claimedGrams, 400);
      expect(dispute.evidenceHash, evidence);

      await submitRejected(
        session,
        endpoints,
        DisputeMessage(
          actorId: processor.actorId,
          disputeId: ids.next(),
          orderId: orderId,
          reasonCode: 1,
          claimedGrams: 100,
          evidenceHash: evidence,
        ),
        processor,
        code: 'dispute_exists',
      );
      await submitRejected(
        session,
        endpoints,
        DisputeResolveMessage(
          actorId: processor.actorId,
          disputeId: disputeId,
          awardBuyerGrams: 600,
          awardSellerGrams: 400,
        ),
        processor,
        code: 'not_arbiter',
      );
      await submitRejected(
        session,
        endpoints,
        DisputeResolveMessage(
          actorId: arbiter.actorId,
          disputeId: disputeId,
          awardBuyerGrams: 600,
          awardSellerGrams: 300,
        ),
        arbiter,
        code: 'bad_award_split',
      );

      final resolved = await submitAccepted(
        session,
        endpoints,
        DisputeResolveMessage(
          actorId: arbiter.actorId,
          disputeId: disputeId,
          awardBuyerGrams: 600,
          awardSellerGrams: 400,
        ),
        arbiter,
      );
      expect(resolved.entityId, disputeId);
      expect(resolved.notices, contains('DISPUTE_RESOLVED'));

      dispute = await endpoints.dispute.get(session, disputeId: disputeId);
      expect(dispute!.status, 'RESOLVED');
      expect(dispute.awardBuyerGrams, 600);
      expect(dispute.awardSellerGrams, 400);
      expect(dispute.resolvedByActorId, arbiter.actorId);
      expect(dispute.resolvedAt, isNotNull);
      expect(dispute.version, 2);

      order = await endpoints.market.order(session, orderId: orderId);
      expect(order!.status, 'RESOLVED');
      expect(order.settlementId, isNotNull);

      final settlement = await endpoints.market.settlement(
        session,
        settlementId: order.settlementId!,
      );
      expect(settlement!.status, 'RESOLVED');
      expect(settlement.quantityGrams, 600);
      expect(settlement.totalPaise, 2500);
      expect(settlement.sellerPayablePaise, 1500);
      expect(settlement.buyerRefundPaise, 1000);
      expect(settlement.buyerLotId, isNotNull);
      expect(settlement.sellerLotId, lotId);

      final buyerLot = await endpoints.market.lot(
        session,
        lotId: settlement.buyerLotId!,
      );
      expect(buyerLot!.ownerActorId, processor.actorId);
      expect(buyerLot.grams, 600);
      final sellerLot = await endpoints.market.lot(session, lotId: lotId);
      expect(sellerLot!.ownerActorId, collector.actorId);
      expect(sellerLot.grams, 400);
      expect(sellerLot.reservedGrams, 0);

      final listing = await endpoints.market.listing(
        session,
        listingId: listingId,
      );
      expect(listing!.soldGrams, 600);
      expect(listing.reservedGrams, 0);
      expect(listing.status, 'ACTIVE');

      final priceTable = await endpoints.market.priceTable(
        session,
        materialCode: 1,
      );
      expect(priceTable, isNotNull);
      expect(priceTable!.medianPricePerKgPaise, 2500);
      expect(priceTable.sampleCount, 1);

      final buyerRep = await endpoints.reputation.score(
        session,
        actorId: processor.actorId,
      );
      final sellerRep = await endpoints.reputation.score(
        session,
        actorId: collector.actorId,
      );
      expect(buyerRep.disputesPartial, 1);
      expect(buyerRep.score, 505);
      expect(sellerRep.disputesPartial, 1);
      expect(sellerRep.score, 505);
    });

    test(
      'failed settlement rolls back every side effect atomically',
      () async {
        final ids = IdGen();
        final lotId = ids.next();
        final listingId = ids.next();
        final orderId = ids.next();
        final expires = nowSeconds() + 3600;

        await createLot(
          session,
          endpoints,
          collector,
          lotId: lotId,
          grams: 2000,
        );
        await createListing(
          session,
          endpoints,
          collector,
          listingId: listingId,
          lotId: lotId,
          quantityGrams: 2000,
          pricePerKgPaise: 2500,
          expiresAt: expires,
        );
        await placeOrder(
          session,
          endpoints,
          processor,
          orderId: orderId,
          listingId: listingId,
          quantityGrams: 2000,
          maxPricePerKgPaise: 3000,
          expiresAt: expires,
        );
        await handoverLot(
          session,
          endpoints,
          collector,
          lotId: lotId,
          to: processor,
          grams: 2000,
        );

        final beforeCheckpoint = await endpoints.ledger.latestCheckpoint(
          session,
        );
        final beforeSeq = beforeCheckpoint!.seq;
        final beforeOrder = await endpoints.market.order(
          session,
          orderId: orderId,
        );
        final beforeLot = await endpoints.market.lot(session, lotId: lotId);
        final beforeListing = await endpoints.market.listing(
          session,
          listingId: listingId,
        );
        expect(beforeOrder!.status, 'IN_TRANSIT');
        expect(beforeLot!.inTransitGrams, 2000);
        expect(beforeListing!.reservedGrams, 2000);

        final raw = session.build();
        await raw.db.unsafeExecute(r'''
CREATE OR REPLACE FUNCTION circuloop_test_fail_price_sample()
RETURNS trigger AS $$
BEGIN
  RAISE EXCEPTION 'forced price sample failure';
END;
$$ LANGUAGE plpgsql;
''');
        await raw.db.unsafeExecute(
          'CREATE TRIGGER circuloop_test_fail_price_sample_trg '
          'BEFORE INSERT ON price_samples FOR EACH ROW '
          'EXECUTE FUNCTION circuloop_test_fail_price_sample()',
        );

        final receiveMessage = LotReceiveMessage(
          actorId: processor.actorId,
          lotId: lotId,
          fromActorId: collector.actorId,
          grams: 2000,
          orderId: orderId,
        );
        final failed = await submitMessage(
          session,
          endpoints,
          receiveMessage,
          processor,
        );
        expect(failed.accepted, isFalse);
        expect(failed.code, 'internal_error');
        expect(failed.receipt, 'ERR internal_error');

        await raw.db.unsafeExecute(
          'DROP TRIGGER IF EXISTS circuloop_test_fail_price_sample_trg '
          'ON price_samples',
        );
        await raw.db.unsafeExecute(
          'DROP FUNCTION IF EXISTS circuloop_test_fail_price_sample()',
        );

        final afterCheckpoint = await endpoints.ledger.latestCheckpoint(
          session,
        );
        expect(afterCheckpoint!.seq, beforeSeq);
        final sync = await endpoints.ledger.syncSince(
          session,
          seq: 0,
          limit: 100,
        );
        expect(sync.entries, hasLength(beforeSeq));
        final signedReceive = SignedMessage.sign(
          receiveMessage,
          processor.privateKeyHex,
        );
        expect(
          await endpoints.ledger.getReceipt(
            session,
            msgId: signedReceive.msgId,
          ),
          isNull,
        );

        final afterOrder = await endpoints.market.order(
          session,
          orderId: orderId,
        );
        expect(afterOrder!.status, 'IN_TRANSIT');
        expect(afterOrder.settlementId, isNull);
        expect(afterOrder.updatedAt, beforeOrder.updatedAt);

        final afterLot = await endpoints.market.lot(session, lotId: lotId);
        expect(afterLot!.ownerActorId, beforeLot.ownerActorId);
        expect(afterLot.grams, beforeLot.grams);
        expect(afterLot.heldGrams, beforeLot.heldGrams);
        expect(afterLot.reservedGrams, beforeLot.reservedGrams);
        expect(afterLot.inTransitGrams, beforeLot.inTransitGrams);
        expect(afterLot.status, beforeLot.status);
        expect(afterLot.updatedAt, beforeLot.updatedAt);

        final afterListing = await endpoints.market.listing(
          session,
          listingId: listingId,
        );
        expect(afterListing!.soldGrams, beforeListing.soldGrams);
        expect(afterListing.reservedGrams, beforeListing.reservedGrams);
        expect(afterListing.status, beforeListing.status);
        expect(afterListing.updatedAt, beforeListing.updatedAt);

        expect(
          await endpoints.market.settlementForOrder(
            session,
            orderId: orderId,
          ),
          isNull,
        );
        final settlements = await endpoints.market.settlements(
          session,
          orderId: orderId,
        );
        expect(settlements, isEmpty);
        expect(
          await endpoints.market.priceTable(session, materialCode: 1),
          isNull,
        );

        final buyerRep = await endpoints.reputation.score(
          session,
          actorId: processor.actorId,
        );
        final sellerRep = await endpoints.reputation.score(
          session,
          actorId: collector.actorId,
        );
        expect(buyerRep.completedOrders, 0);
        expect(buyerRep.score, 500);
        expect(sellerRep.completedOrders, 0);
        expect(sellerRep.score, 500);

        // The same signed message succeeds once the settlement failure is
        // removed; the failed attempt left no duplicate or sequence gap.
        final retried = await submitAccepted(
          session,
          endpoints,
          receiveMessage,
          processor,
        );
        expect(retried.duplicate, isFalse);
        expect(retried.seq, beforeSeq + 1);
        expect(retried.notices, contains('SETTLEMENT_COMPLETED'));
        final settledOrder = await endpoints.market.order(
          session,
          orderId: orderId,
        );
        expect(settledOrder!.status, 'SETTLED');
        expect(settledOrder.settlementId, isNotNull);
      },
    );
  });

  withServerpod(
    'Part B reserve race',
    (session, endpoints) {
      final seller = actorFromSeed('seller', 1);
      final buyerA = actorFromSeed('buyer-a', 33);
      final buyerB = actorFromSeed('buyer-b', 65);

      setUp(() async {
        await registerActors(session, endpoints, [seller, buyerA, buyerB]);
      });

      test('concurrent orders on the same listing have exactly one winner',
          () async {
        final ids = IdGen();
        final lotId = ids.next();
        final listingId = ids.next();
        final orderA = ids.next();
        final orderB = ids.next();
        final expires = nowSeconds() + 3600;

        await createLot(
          session,
          endpoints,
          seller,
          lotId: lotId,
          grams: 5000,
        );
        await createListing(
          session,
          endpoints,
          seller,
          listingId: listingId,
          lotId: lotId,
          quantityGrams: 3000,
          pricePerKgPaise: 2500,
          expiresAt: expires,
        );

        final signedA = SignedMessage.sign(
          OrderMessage(
            actorId: buyerA.actorId,
            orderId: orderA,
            listingId: listingId,
            quantityGrams: 2000,
            maxPricePerKgPaise: 2600,
            expiresAt: expires,
          ),
          buyerA.privateKeyHex,
        );
        final signedB = SignedMessage.sign(
          OrderMessage(
            actorId: buyerB.actorId,
            orderId: orderB,
            listingId: listingId,
            quantityGrams: 2000,
            maxPricePerKgPaise: 2600,
            expiresAt: expires,
          ),
          buyerB.privateKeyHex,
        );

        final results = await Future.wait([
          endpoints.ledger.submit(
            session,
            ByteData.sublistView(signedA.raw),
          ),
          endpoints.ledger.submit(
            session,
            ByteData.sublistView(signedB.raw),
          ),
        ]);
        final winners = results.where((result) => result.accepted).toList();
        final losers = results.where((result) => !result.accepted).toList();
        expect(winners, hasLength(1));
        expect(losers, hasLength(1));
        expect(winners.single.status, 'ACCEPTED');
        expect(winners.single.duplicate, isFalse);
        expect(losers.single.code, 'insufficient_listing_grams');
        expect(losers.single.receipt, 'ERR insufficient_listing_grams');

        final listing = await endpoints.market.listing(
          session,
          listingId: listingId,
        );
        expect(listing!.reservedGrams, 2000);
        expect(listing.soldGrams, 0);
        expect(listing.availableGrams, 1000);

        final lot = await endpoints.market.lot(session, lotId: lotId);
        expect(lot!.reservedGrams, 2000);

        final orders = await endpoints.market.orders(
          session,
          listingId: listingId,
        );
        expect(orders, hasLength(1));
        expect(orders.single.status, 'RESERVED');
        expect(orders.single.quantityGrams, 2000);
        expect(orders.single.orderId, winners.single.entityId);
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
