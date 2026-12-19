import 'package:serverpod/serverpod.dart';

import '../services/market_service.dart';

/// Expires a RESERVED order when its reservation deadline passes.
class OrderExpiryFutureCall extends FutureCall {
  Future<void> expireOrder(Session session, String orderId) async {
    await MarketService.expireOrderById(session, orderId);
  }
}
