import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/credit_service.dart';

class CreditEndpoint extends Endpoint {
  Future<CreditBalanceView> balance(
    Session session, {
    required String actorId,
    int? asOf,
  }) {
    return CreditService.balance(session, actorId: actorId, asOf: asOf);
  }

  Future<List<CreditEventView>> history(
    Session session, {
    required String actorId,
    int? limit,
  }) {
    return CreditService.history(session, actorId: actorId, limit: limit);
  }

  Future<VestingView> vesting(
    Session session, {
    required String actorId,
    int? asOf,
  }) {
    return CreditService.vesting(session, actorId: actorId, asOf: asOf);
  }
}
