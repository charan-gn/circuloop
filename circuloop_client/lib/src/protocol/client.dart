/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'dart:typed_data' as _idt;
import 'package:circuloop_client/src/protocol/actor_view.dart' as _inff25rc;
import 'package:circuloop_client/src/protocol/checkpoint_view.dart'
    as _iiw2wnko;
import 'package:circuloop_client/src/protocol/credit_balance_view.dart'
    as _i0npcb5g;
import 'package:circuloop_client/src/protocol/credit_event_view.dart'
    as _i7rrtsw6;
import 'package:circuloop_client/src/protocol/dispute_view.dart' as _i3q8p5d9;
import 'package:circuloop_client/src/protocol/ledger_batch_result.dart'
    as _iou6utck;
import 'package:circuloop_client/src/protocol/ledger_submit_result.dart'
    as _i95uefb0;
import 'package:circuloop_client/src/protocol/ledger_sync_view.dart'
    as _i3tt4bzi;
import 'package:circuloop_client/src/protocol/listing_view.dart' as _iq2fhem4;
import 'package:circuloop_client/src/protocol/lot_lineage_view.dart'
    as _iu801qnk;
import 'package:circuloop_client/src/protocol/lot_view.dart' as _idnya17a;
import 'package:circuloop_client/src/protocol/notice_view.dart' as _imvy8qrw;
import 'package:circuloop_client/src/protocol/order_view.dart' as _it6hdvvh;
import 'package:circuloop_client/src/protocol/price_table_view.dart'
    as _i2i6mhpy;
import 'package:circuloop_client/src/protocol/receipt_view.dart' as _i0pljvpu;
import 'package:circuloop_client/src/protocol/reputation_view.dart'
    as _iffs58ew;
import 'package:circuloop_client/src/protocol/settlement_view.dart'
    as _i4n5ojyn;
import 'package:circuloop_client/src/protocol/vesting_view.dart' as _iayp3sxf;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// {@category Endpoint}
class EndpointActor extends _isc.EndpointRef {
  EndpointActor(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'actor';

  _ida.Future<_inff25rc.ActorView> registerActor({
    required String publicKeyHex,
    String? displayName,
    String? role,
    String? status,
  }) => caller.callServerEndpoint<_inff25rc.ActorView>(
    'actor',
    'registerActor',
    {
      'publicKeyHex': publicKeyHex,
      'displayName': displayName,
      'role': role,
      'status': status,
    },
  );

  /// Registers (or updates) an actor from its public key and role.
  _ida.Future<_inff25rc.ActorView> register({
    required String publicKeyHex,
    String? role,
    String? displayName,
  }) => caller.callServerEndpoint<_inff25rc.ActorView>(
    'actor',
    'register',
    {
      'publicKeyHex': publicKeyHex,
      'role': role,
      'displayName': displayName,
    },
  );

  _ida.Future<_inff25rc.ActorView?> getActor({required String actorId}) =>
      caller.callServerEndpoint<_inff25rc.ActorView?>(
        'actor',
        'getActor',
        {'actorId': actorId},
      );

  _ida.Future<List<_inff25rc.ActorView>> listActors({int? limit}) =>
      caller.callServerEndpoint<List<_inff25rc.ActorView>>(
        'actor',
        'listActors',
        {'limit': limit},
      );

  /// Streams signed notices addressed to [actorId], starting with a snapshot
  /// of persisted notices followed by live updates.
  _ida.Stream<_imvy8qrw.NoticeView> watchNotices({required String actorId}) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_imvy8qrw.NoticeView>,
        _imvy8qrw.NoticeView
      >(
        'actor',
        'watchNotices',
        {'actorId': actorId},
        {},
      );
}

/// {@category Endpoint}
class EndpointCredit extends _isc.EndpointRef {
  EndpointCredit(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'credit';

  _ida.Future<_i0npcb5g.CreditBalanceView> balance({
    required String actorId,
    int? asOf,
  }) => caller.callServerEndpoint<_i0npcb5g.CreditBalanceView>(
    'credit',
    'balance',
    {
      'actorId': actorId,
      'asOf': asOf,
    },
  );

  _ida.Future<List<_i7rrtsw6.CreditEventView>> history({
    required String actorId,
    int? limit,
  }) => caller.callServerEndpoint<List<_i7rrtsw6.CreditEventView>>(
    'credit',
    'history',
    {
      'actorId': actorId,
      'limit': limit,
    },
  );

  _ida.Future<_iayp3sxf.VestingView> vesting({
    required String actorId,
    int? asOf,
  }) => caller.callServerEndpoint<_iayp3sxf.VestingView>(
    'credit',
    'vesting',
    {
      'actorId': actorId,
      'asOf': asOf,
    },
  );
}

/// {@category Endpoint}
class EndpointDispute extends _isc.EndpointRef {
  EndpointDispute(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'dispute';

  _ida.Future<List<_i3q8p5d9.DisputeView>> list({
    String? orderId,
    String? status,
    String? openedByActorId,
    int? limit,
  }) => caller.callServerEndpoint<List<_i3q8p5d9.DisputeView>>(
    'dispute',
    'list',
    {
      'orderId': orderId,
      'status': status,
      'openedByActorId': openedByActorId,
      'limit': limit,
    },
  );

  _ida.Future<_i3q8p5d9.DisputeView?> get({required String disputeId}) =>
      caller.callServerEndpoint<_i3q8p5d9.DisputeView?>(
        'dispute',
        'get',
        {'disputeId': disputeId},
      );

  _ida.Stream<_i3q8p5d9.DisputeView> watch() =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_i3q8p5d9.DisputeView>,
        _i3q8p5d9.DisputeView
      >(
        'dispute',
        'watch',
        {},
        {},
      );
}

/// {@category Endpoint}
class EndpointLedger extends _isc.EndpointRef {
  EndpointLedger(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'ledger';

  _ida.Future<_i95uefb0.LedgerSubmitResult> submit(
    _idt.ByteData signedMessage,
  ) => caller.callServerEndpoint<_i95uefb0.LedgerSubmitResult>(
    'ledger',
    'submit',
    {'signedMessage': signedMessage},
  );

  /// Submits a batch of signed messages in order. Batches over the hard cap
  /// are rejected as a whole without processing any message.
  _ida.Future<_iou6utck.LedgerBatchResult> submitBatch(
    List<_idt.ByteData> signedMessages,
  ) => caller.callServerEndpoint<_iou6utck.LedgerBatchResult>(
    'ledger',
    'submitBatch',
    {'signedMessages': signedMessages},
  );

  _ida.Future<_i0pljvpu.ReceiptView?> getReceipt({required String msgId}) =>
      caller.callServerEndpoint<_i0pljvpu.ReceiptView?>(
        'ledger',
        'getReceipt',
        {'msgId': msgId},
      );

  _ida.Future<_i3tt4bzi.LedgerSyncView> syncSince({
    required int seq,
    int? limit,
  }) => caller.callServerEndpoint<_i3tt4bzi.LedgerSyncView>(
    'ledger',
    'syncSince',
    {
      'seq': seq,
      'limit': limit,
    },
  );

  _ida.Future<_iiw2wnko.CheckpointView?> latestCheckpoint() =>
      caller.callServerEndpoint<_iiw2wnko.CheckpointView?>(
        'ledger',
        'latestCheckpoint',
        {},
      );
}

/// {@category Endpoint}
class EndpointLot extends _isc.EndpointRef {
  EndpointLot(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'lot';

  _ida.Future<_idnya17a.LotView?> getLot({required String lotId}) =>
      caller.callServerEndpoint<_idnya17a.LotView?>(
        'lot',
        'getLot',
        {'lotId': lotId},
      );

  _ida.Future<_iu801qnk.LotLineageView?> lineage({required String lotId}) =>
      caller.callServerEndpoint<_iu801qnk.LotLineageView?>(
        'lot',
        'lineage',
        {'lotId': lotId},
      );

  _ida.Future<List<_idnya17a.LotView>> lotsHeldBy({
    required String actorId,
    int? limit,
  }) => caller.callServerEndpoint<List<_idnya17a.LotView>>(
    'lot',
    'lotsHeldBy',
    {
      'actorId': actorId,
      'limit': limit,
    },
  );
}

/// {@category Endpoint}
class EndpointMarket extends _isc.EndpointRef {
  EndpointMarket(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'market';

  _ida.Future<List<_iq2fhem4.ListingView>> listings({
    String? ownerActorId,
    String? material,
    int? materialCode,
    String? status,
    int? limit,
  }) => caller.callServerEndpoint<List<_iq2fhem4.ListingView>>(
    'market',
    'listings',
    {
      'ownerActorId': ownerActorId,
      'material': material,
      'materialCode': materialCode,
      'status': status,
      'limit': limit,
    },
  );

  _ida.Future<_iq2fhem4.ListingView?> listing({required String listingId}) =>
      caller.callServerEndpoint<_iq2fhem4.ListingView?>(
        'market',
        'listing',
        {'listingId': listingId},
      );

  _ida.Future<List<_it6hdvvh.OrderView>> orders({
    String? buyerActorId,
    String? sellerActorId,
    String? status,
    String? listingId,
    int? limit,
  }) => caller.callServerEndpoint<List<_it6hdvvh.OrderView>>(
    'market',
    'orders',
    {
      'buyerActorId': buyerActorId,
      'sellerActorId': sellerActorId,
      'status': status,
      'listingId': listingId,
      'limit': limit,
    },
  );

  _ida.Future<_it6hdvvh.OrderView?> order({required String orderId}) =>
      caller.callServerEndpoint<_it6hdvvh.OrderView?>(
        'market',
        'order',
        {'orderId': orderId},
      );

  _ida.Future<List<_i2i6mhpy.PriceTableView>> priceTables() =>
      caller.callServerEndpoint<List<_i2i6mhpy.PriceTableView>>(
        'market',
        'priceTables',
        {},
      );

  _ida.Future<_i2i6mhpy.PriceTableView?> priceTable({
    required int materialCode,
  }) => caller.callServerEndpoint<_i2i6mhpy.PriceTableView?>(
    'market',
    'priceTable',
    {'materialCode': materialCode},
  );

  _ida.Future<List<_i4n5ojyn.SettlementView>> settlements({
    String? buyerActorId,
    String? sellerActorId,
    String? orderId,
    int? limit,
  }) => caller.callServerEndpoint<List<_i4n5ojyn.SettlementView>>(
    'market',
    'settlements',
    {
      'buyerActorId': buyerActorId,
      'sellerActorId': sellerActorId,
      'orderId': orderId,
      'limit': limit,
    },
  );

  _ida.Future<_i4n5ojyn.SettlementView?> settlement({
    required String settlementId,
  }) => caller.callServerEndpoint<_i4n5ojyn.SettlementView?>(
    'market',
    'settlement',
    {'settlementId': settlementId},
  );

  _ida.Future<_i4n5ojyn.SettlementView?> settlementForOrder({
    required String orderId,
  }) => caller.callServerEndpoint<_i4n5ojyn.SettlementView?>(
    'market',
    'settlementForOrder',
    {'orderId': orderId},
  );

  _ida.Future<List<_idnya17a.LotView>> lots({
    String? ownerActorId,
    String? status,
    int? materialCode,
    String? material,
    int? limit,
  }) => caller.callServerEndpoint<List<_idnya17a.LotView>>(
    'market',
    'lots',
    {
      'ownerActorId': ownerActorId,
      'status': status,
      'materialCode': materialCode,
      'material': material,
      'limit': limit,
    },
  );

  _ida.Future<_idnya17a.LotView?> lot({required String lotId}) =>
      caller.callServerEndpoint<_idnya17a.LotView?>(
        'market',
        'lot',
        {'lotId': lotId},
      );
}

/// {@category Endpoint}
class EndpointReputation extends _isc.EndpointRef {
  EndpointReputation(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'reputation';

  _ida.Future<_iffs58ew.ReputationView> score({required String actorId}) =>
      caller.callServerEndpoint<_iffs58ew.ReputationView>(
        'reputation',
        'score',
        {'actorId': actorId},
      );

  _ida.Future<List<_iffs58ew.ReputationView>> leaderboard({int? limit}) =>
      caller.callServerEndpoint<List<_iffs58ew.ReputationView>>(
        'reputation',
        'leaderboard',
        {'limit': limit},
      );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointActor actor = EndpointActor(this);

  late final EndpointCredit credit = EndpointCredit(this);

  late final EndpointDispute dispute = EndpointDispute(this);

  late final EndpointLedger ledger = EndpointLedger(this);

  late final EndpointLot lot = EndpointLot(this);

  late final EndpointMarket market = EndpointMarket(this);

  late final EndpointReputation reputation = EndpointReputation(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'actor': actor,
    'credit': credit,
    'dispute': dispute,
    'ledger': ledger,
    'lot': lot,
    'market': market,
    'reputation': reputation,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
