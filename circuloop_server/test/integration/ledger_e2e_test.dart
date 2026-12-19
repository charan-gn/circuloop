import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:test/test.dart';

import '../support/test_support.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Full Part B marketplace flow', (session, endpoints) {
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
      'collect -> handover -> receive -> process -> mint -> list -> order -> settle',
      () async {
        final ids = IdGen();
        final lotId = ids.next();
        final processedLotId = ids.next();
        final listingId = ids.next();
        final orderId = ids.next();
        final expires = nowSeconds() + 3600;

        await createLot(
          session,
          endpoints,
          collector,
          lotId: lotId,
          grams: 10000,
        );

        // Hand over 4000g to the processor (direct transfer, no order).
        await submitAccepted(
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
        // Receive creates a partial child lot owned by the processor.
        final receiveResult = await submitAccepted(
          session,
          endpoints,
          LotReceiveMessage(
            actorId: processor.actorId,
            lotId: lotId,
            fromActorId: collector.actorId,
            grams: 4000,
          ),
          processor,
        );
        final receivedLotId = receiveResult.entityId;
        expect(receivedLotId, isNot(lotId));
        var receivedLot = await endpoints.market.lot(
          session,
          lotId: receivedLotId,
        );
        expect(receivedLot!.ownerActorId, processor.actorId);
        expect(receivedLot.grams, 4000);
        expect(receivedLot.status, 'HELD');

        // Process 4000g at 80% yield -> 3200g PROCESSED.
        await submitAccepted(
          session,
          endpoints,
          LotProcessMessage(
            actorId: processor.actorId,
            inputLotId: receivedLotId,
            outputLotId: processedLotId,
            inputGrams: 4000,
            outputGrams: 3200,
            yieldBps: 8000,
          ),
          processor,
        );
        final processedLot = await endpoints.market.lot(
          session,
          lotId: processedLotId,
        );
        expect(processedLot!.ownerActorId, processor.actorId);
        expect(processedLot.grams, 3200);
        expect(processedLot.status, 'PROCESSED');

        // Mint credits for the processed lot, fully vested immediately.
        final mintResult = await submitAccepted(
          session,
          endpoints,
          CreditMintMessage(
            actorId: processor.actorId,
            lotId: processedLotId,
            grams: 3200,
            vestingStart: nowSeconds(),
            vestingDurationSecs: 0,
          ),
          processor,
        );
        expect(mintResult.notices, contains('CREDIT_MINTED'));
        final balance = await endpoints.credit.balance(
          session,
          actorId: processor.actorId,
        );
        expect(balance.totalGrams, 3200);
        expect(balance.availableGrams, 3200);

        // List 2000g of the processed lot at 2500 paise/kg.
        await submitAccepted(
          session,
          endpoints,
          ListingMessage(
            actorId: processor.actorId,
            listingId: listingId,
            lotId: processedLotId,
            quantityGrams: 2000,
            pricePerKgPaise: 2500,
            expiresAt: expires,
          ),
          processor,
        );

        // Recycler orders 2000g.
        await submitAccepted(
          session,
          endpoints,
          OrderMessage(
            actorId: recycler.actorId,
            orderId: orderId,
            listingId: listingId,
            quantityGrams: 2000,
            maxPricePerKgPaise: 2600,
            expiresAt: expires,
          ),
          recycler,
        );
        var order = await endpoints.market.order(session, orderId: orderId);
        expect(order!.status, 'RESERVED');
        expect(order.totalPaise, 5000);
        var lotView = await endpoints.market.lot(
          session,
          lotId: processedLotId,
        );
        expect(lotView!.reservedGrams, 2000);

        // Seller hands over the reserved 2000g; order becomes IN_TRANSIT.
        final handover = await submitAccepted(
          session,
          endpoints,
          LotHandoverMessage(
            actorId: processor.actorId,
            lotId: processedLotId,
            toActorId: recycler.actorId,
            grams: 2000,
          ),
          processor,
        );
        expect(handover.notices, contains('ORDER_IN_TRANSIT'));
        order = await endpoints.market.order(session, orderId: orderId);
        expect(order!.status, 'IN_TRANSIT');

        // Buyer receives referencing the order -> atomic settlement.
        final settlementResult = await submitAccepted(
          session,
          endpoints,
          LotReceiveMessage(
            actorId: recycler.actorId,
            lotId: processedLotId,
            fromActorId: processor.actorId,
            grams: 2000,
            orderId: orderId,
          ),
          recycler,
        );
        expect(settlementResult.entityId, orderId);
        expect(settlementResult.notices, contains('SETTLEMENT_COMPLETED'));

        order = await endpoints.market.order(session, orderId: orderId);
        expect(order!.status, 'SETTLED');
        expect(order.settlementId, isNotNull);

        final settlement = await endpoints.market.settlementForOrder(
          session,
          orderId: orderId,
        );
        expect(settlement, isNotNull);
        expect(settlement!.status, 'SETTLED');
        expect(settlement.quantityGrams, 2000);
        expect(settlement.totalPaise, 5000);
        expect(settlement.sellerPayablePaise, 5000);
        expect(settlement.buyerRefundPaise, 0);
        expect(settlement.buyerLotId, isNotNull);

        final buyerLot = await endpoints.market.lot(
          session,
          lotId: settlement.buyerLotId!,
        );
        expect(buyerLot!.ownerActorId, recycler.actorId);
        expect(buyerLot.grams, 2000);
        expect(buyerLot.status, 'PROCESSED');

        final listing = await endpoints.market.listing(
          session,
          listingId: listingId,
        );
        expect(listing!.status, 'SOLD');
        expect(listing.soldGrams, 2000);
        expect(listing.reservedGrams, 0);

        final priceTable = await endpoints.market.priceTable(
          session,
          materialCode: MaterialCode.pet.code,
        );
        expect(priceTable, isNotNull);
        expect(priceTable!.medianPricePerKgPaise, 2500);
        expect(priceTable.sampleCount, 1);

        final sellerRep = await endpoints.reputation.score(
          session,
          actorId: processor.actorId,
        );
        final buyerRep = await endpoints.reputation.score(
          session,
          actorId: recycler.actorId,
        );
        expect(sellerRep.score, 510);
        expect(sellerRep.completedOrders, 1);
        expect(buyerRep.score, 510);
        expect(buyerRep.completedOrders, 1);

        // Remaining 1200g of the processed lot still belongs to the seller.
        final remaining = await endpoints.market.lot(
          session,
          lotId: processedLotId,
        );
        expect(remaining!.ownerActorId, processor.actorId);
        expect(remaining.grams, 1200);
        expect(remaining.status, 'PROCESSED');

        // Re-submitting the exact same signed message is idempotent.
        final signed = SignedMessage.sign(
          LotReceiveMessage(
            actorId: recycler.actorId,
            lotId: processedLotId,
            fromActorId: processor.actorId,
            grams: 2000,
            orderId: orderId,
          ),
          recycler.privateKeyHex,
        );
        // Note: Signing is deterministic, so the same message yields the same
        // msgId and must return the stored receipt as a duplicate.
        final duplicate = await endpoints.ledger.submit(
          session,
          signed.raw.buffer.asByteData(
            signed.raw.offsetInBytes,
            signed.raw.lengthInBytes,
          ),
        );
        expect(duplicate.accepted, isTrue);
        expect(duplicate.duplicate, isTrue);
        expect(duplicate.receipt, settlementResult.receipt);
      },
    );
  });
}
