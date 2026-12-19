import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/lot_service.dart';
import '../services/market_service.dart';

class MarketEndpoint extends Endpoint {
  Future<List<ListingView>> listings(
    Session session, {
    String? ownerActorId,
    String? material,
    int? materialCode,
    String? status,
    int? limit,
  }) {
    return MarketService.listings(
      session,
      ownerActorId: ownerActorId,
      material: material,
      materialCode: materialCode,
      status: status,
      limit: limit,
    );
  }

  Future<ListingView?> listing(
    Session session, {
    required String listingId,
  }) {
    return MarketService.listing(session, listingId);
  }

  Future<List<OrderView>> orders(
    Session session, {
    String? buyerActorId,
    String? sellerActorId,
    String? status,
    String? listingId,
    int? limit,
  }) {
    return MarketService.orders(
      session,
      buyerActorId: buyerActorId,
      sellerActorId: sellerActorId,
      status: status,
      listingId: listingId,
      limit: limit,
    );
  }

  Future<OrderView?> order(Session session, {required String orderId}) {
    return MarketService.order(session, orderId);
  }

  Future<List<PriceTableView>> priceTables(Session session) {
    return MarketService.priceTables(session);
  }

  Future<PriceTableView?> priceTable(
    Session session, {
    required int materialCode,
  }) {
    return MarketService.priceTable(session, materialCode);
  }

  Future<List<SettlementView>> settlements(
    Session session, {
    String? buyerActorId,
    String? sellerActorId,
    String? orderId,
    int? limit,
  }) {
    return MarketService.settlements(
      session,
      buyerActorId: buyerActorId,
      sellerActorId: sellerActorId,
      orderId: orderId,
      limit: limit,
    );
  }

  Future<SettlementView?> settlement(
    Session session, {
    required String settlementId,
  }) {
    return MarketService.settlement(session, settlementId);
  }

  Future<SettlementView?> settlementForOrder(
    Session session, {
    required String orderId,
  }) {
    return MarketService.settlementForOrder(session, orderId);
  }

  Future<List<LotView>> lots(
    Session session, {
    String? ownerActorId,
    String? status,
    int? materialCode,
    String? material,
    int? limit,
  }) {
    return LotService.lots(
      session,
      ownerActorId: ownerActorId,
      status: status,
      materialCode: materialCode,
      material: material,
      limit: limit,
    );
  }

  Future<LotView?> lot(Session session, {required String lotId}) {
    return LotService.lot(session, lotId);
  }
}
