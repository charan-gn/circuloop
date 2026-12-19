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
import 'dart:typed_data' as _idt;
import 'package:circuloop_server/src/generated/future_calls.dart' as _iwob4wdn;
import 'package:serverpod/serverpod.dart' as _is;
import '../endpoints/actor_endpoint.dart' as _i4jybr9d;
import '../endpoints/credit_endpoint.dart' as _ifrw2vip;
import '../endpoints/dispute_endpoint.dart' as _i7fdsxrw;
import '../endpoints/ledger_endpoint.dart' as _icwojbcf;
import '../endpoints/lot_endpoint.dart' as _i6hhfich;
import '../endpoints/market_endpoint.dart' as _iclbg7o9;
import '../endpoints/reputation_endpoint.dart' as _iimcg8qa;
export 'future_calls.dart' show ServerpodFutureCallsGetter;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'actor': _i4jybr9d.ActorEndpoint()
        ..initialize(
          server,
          'actor',
          null,
        ),
      'credit': _ifrw2vip.CreditEndpoint()
        ..initialize(
          server,
          'credit',
          null,
        ),
      'dispute': _i7fdsxrw.DisputeEndpoint()
        ..initialize(
          server,
          'dispute',
          null,
        ),
      'ledger': _icwojbcf.LedgerEndpoint()
        ..initialize(
          server,
          'ledger',
          null,
        ),
      'lot': _i6hhfich.LotEndpoint()
        ..initialize(
          server,
          'lot',
          null,
        ),
      'market': _iclbg7o9.MarketEndpoint()
        ..initialize(
          server,
          'market',
          null,
        ),
      'reputation': _iimcg8qa.ReputationEndpoint()
        ..initialize(
          server,
          'reputation',
          null,
        ),
    };
    connectors['actor'] = _is.EndpointConnector(
      name: 'actor',
      endpoint: endpoints['actor']!,
      methodConnectors: {
        'registerActor': _is.MethodConnector(
          name: 'registerActor',
          params: {
            'publicKeyHex': _is.ParameterDescription(
              name: 'publicKeyHex',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'displayName': _is.ParameterDescription(
              name: 'displayName',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'role': _is.ParameterDescription(
              name: 'role',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['actor'] as _i4jybr9d.ActorEndpoint).registerActor(
                    session,
                    publicKeyHex: params['publicKeyHex'],
                    displayName: params['displayName'],
                    role: params['role'],
                    status: params['status'],
                  ),
        ),
        'register': _is.MethodConnector(
          name: 'register',
          params: {
            'publicKeyHex': _is.ParameterDescription(
              name: 'publicKeyHex',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'role': _is.ParameterDescription(
              name: 'role',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'displayName': _is.ParameterDescription(
              name: 'displayName',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['actor'] as _i4jybr9d.ActorEndpoint).register(
                    session,
                    publicKeyHex: params['publicKeyHex'],
                    role: params['role'],
                    displayName: params['displayName'],
                  ),
        ),
        'getActor': _is.MethodConnector(
          name: 'getActor',
          params: {
            'actorId': _is.ParameterDescription(
              name: 'actorId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['actor'] as _i4jybr9d.ActorEndpoint).getActor(
                    session,
                    actorId: params['actorId'],
                  ),
        ),
        'listActors': _is.MethodConnector(
          name: 'listActors',
          params: {
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['actor'] as _i4jybr9d.ActorEndpoint).listActors(
                    session,
                    limit: params['limit'],
                  ),
        ),
        'watchNotices': _is.MethodStreamConnector(
          name: 'watchNotices',
          params: {
            'actorId': _is.ParameterDescription(
              name: 'actorId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['actor'] as _i4jybr9d.ActorEndpoint).watchNotices(
                session,
                actorId: params['actorId'],
              ),
        ),
      },
    );
    connectors['credit'] = _is.EndpointConnector(
      name: 'credit',
      endpoint: endpoints['credit']!,
      methodConnectors: {
        'balance': _is.MethodConnector(
          name: 'balance',
          params: {
            'actorId': _is.ParameterDescription(
              name: 'actorId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'asOf': _is.ParameterDescription(
              name: 'asOf',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['credit'] as _ifrw2vip.CreditEndpoint).balance(
                    session,
                    actorId: params['actorId'],
                    asOf: params['asOf'],
                  ),
        ),
        'history': _is.MethodConnector(
          name: 'history',
          params: {
            'actorId': _is.ParameterDescription(
              name: 'actorId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['credit'] as _ifrw2vip.CreditEndpoint).history(
                    session,
                    actorId: params['actorId'],
                    limit: params['limit'],
                  ),
        ),
        'vesting': _is.MethodConnector(
          name: 'vesting',
          params: {
            'actorId': _is.ParameterDescription(
              name: 'actorId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'asOf': _is.ParameterDescription(
              name: 'asOf',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['credit'] as _ifrw2vip.CreditEndpoint).vesting(
                    session,
                    actorId: params['actorId'],
                    asOf: params['asOf'],
                  ),
        ),
      },
    );
    connectors['dispute'] = _is.EndpointConnector(
      name: 'dispute',
      endpoint: endpoints['dispute']!,
      methodConnectors: {
        'list': _is.MethodConnector(
          name: 'list',
          params: {
            'orderId': _is.ParameterDescription(
              name: 'orderId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'openedByActorId': _is.ParameterDescription(
              name: 'openedByActorId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['dispute'] as _i7fdsxrw.DisputeEndpoint).list(
                    session,
                    orderId: params['orderId'],
                    status: params['status'],
                    openedByActorId: params['openedByActorId'],
                    limit: params['limit'],
                  ),
        ),
        'get': _is.MethodConnector(
          name: 'get',
          params: {
            'disputeId': _is.ParameterDescription(
              name: 'disputeId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['dispute'] as _i7fdsxrw.DisputeEndpoint).get(
                    session,
                    disputeId: params['disputeId'],
                  ),
        ),
        'watch': _is.MethodStreamConnector(
          name: 'watch',
          params: {},
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['dispute'] as _i7fdsxrw.DisputeEndpoint).watch(
                session,
              ),
        ),
      },
    );
    connectors['ledger'] = _is.EndpointConnector(
      name: 'ledger',
      endpoint: endpoints['ledger']!,
      methodConnectors: {
        'submit': _is.MethodConnector(
          name: 'submit',
          params: {
            'signedMessage': _is.ParameterDescription(
              name: 'signedMessage',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ledger'] as _icwojbcf.LedgerEndpoint).submit(
                    session,
                    params['signedMessage'],
                  ),
        ),
        'submitBatch': _is.MethodConnector(
          name: 'submitBatch',
          params: {
            'signedMessages': _is.ParameterDescription(
              name: 'signedMessages',
              type: _is.getType<List<_idt.ByteData>>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ledger'] as _icwojbcf.LedgerEndpoint).submitBatch(
                    session,
                    params['signedMessages'],
                  ),
        ),
        'getReceipt': _is.MethodConnector(
          name: 'getReceipt',
          params: {
            'msgId': _is.ParameterDescription(
              name: 'msgId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ledger'] as _icwojbcf.LedgerEndpoint).getReceipt(
                    session,
                    msgId: params['msgId'],
                  ),
        ),
        'syncSince': _is.MethodConnector(
          name: 'syncSince',
          params: {
            'seq': _is.ParameterDescription(
              name: 'seq',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['ledger'] as _icwojbcf.LedgerEndpoint).syncSince(
                    session,
                    seq: params['seq'],
                    limit: params['limit'],
                  ),
        ),
        'latestCheckpoint': _is.MethodConnector(
          name: 'latestCheckpoint',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ledger'] as _icwojbcf.LedgerEndpoint)
                  .latestCheckpoint(session),
        ),
      },
    );
    connectors['lot'] = _is.EndpointConnector(
      name: 'lot',
      endpoint: endpoints['lot']!,
      methodConnectors: {
        'getLot': _is.MethodConnector(
          name: 'getLot',
          params: {
            'lotId': _is.ParameterDescription(
              name: 'lotId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['lot'] as _i6hhfich.LotEndpoint).getLot(
                session,
                lotId: params['lotId'],
              ),
        ),
        'lineage': _is.MethodConnector(
          name: 'lineage',
          params: {
            'lotId': _is.ParameterDescription(
              name: 'lotId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['lot'] as _i6hhfich.LotEndpoint).lineage(
                session,
                lotId: params['lotId'],
              ),
        ),
        'lotsHeldBy': _is.MethodConnector(
          name: 'lotsHeldBy',
          params: {
            'actorId': _is.ParameterDescription(
              name: 'actorId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['lot'] as _i6hhfich.LotEndpoint).lotsHeldBy(
                session,
                actorId: params['actorId'],
                limit: params['limit'],
              ),
        ),
      },
    );
    connectors['market'] = _is.EndpointConnector(
      name: 'market',
      endpoint: endpoints['market']!,
      methodConnectors: {
        'listings': _is.MethodConnector(
          name: 'listings',
          params: {
            'ownerActorId': _is.ParameterDescription(
              name: 'ownerActorId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'material': _is.ParameterDescription(
              name: 'material',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'materialCode': _is.ParameterDescription(
              name: 'materialCode',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['market'] as _iclbg7o9.MarketEndpoint).listings(
                    session,
                    ownerActorId: params['ownerActorId'],
                    material: params['material'],
                    materialCode: params['materialCode'],
                    status: params['status'],
                    limit: params['limit'],
                  ),
        ),
        'listing': _is.MethodConnector(
          name: 'listing',
          params: {
            'listingId': _is.ParameterDescription(
              name: 'listingId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['market'] as _iclbg7o9.MarketEndpoint).listing(
                    session,
                    listingId: params['listingId'],
                  ),
        ),
        'orders': _is.MethodConnector(
          name: 'orders',
          params: {
            'buyerActorId': _is.ParameterDescription(
              name: 'buyerActorId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'sellerActorId': _is.ParameterDescription(
              name: 'sellerActorId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'listingId': _is.ParameterDescription(
              name: 'listingId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['market'] as _iclbg7o9.MarketEndpoint).orders(
                    session,
                    buyerActorId: params['buyerActorId'],
                    sellerActorId: params['sellerActorId'],
                    status: params['status'],
                    listingId: params['listingId'],
                    limit: params['limit'],
                  ),
        ),
        'order': _is.MethodConnector(
          name: 'order',
          params: {
            'orderId': _is.ParameterDescription(
              name: 'orderId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['market'] as _iclbg7o9.MarketEndpoint).order(
                    session,
                    orderId: params['orderId'],
                  ),
        ),
        'priceTables': _is.MethodConnector(
          name: 'priceTables',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['market'] as _iclbg7o9.MarketEndpoint)
                  .priceTables(session),
        ),
        'priceTable': _is.MethodConnector(
          name: 'priceTable',
          params: {
            'materialCode': _is.ParameterDescription(
              name: 'materialCode',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['market'] as _iclbg7o9.MarketEndpoint).priceTable(
                    session,
                    materialCode: params['materialCode'],
                  ),
        ),
        'settlements': _is.MethodConnector(
          name: 'settlements',
          params: {
            'buyerActorId': _is.ParameterDescription(
              name: 'buyerActorId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'sellerActorId': _is.ParameterDescription(
              name: 'sellerActorId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'orderId': _is.ParameterDescription(
              name: 'orderId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['market'] as _iclbg7o9.MarketEndpoint).settlements(
                    session,
                    buyerActorId: params['buyerActorId'],
                    sellerActorId: params['sellerActorId'],
                    orderId: params['orderId'],
                    limit: params['limit'],
                  ),
        ),
        'settlement': _is.MethodConnector(
          name: 'settlement',
          params: {
            'settlementId': _is.ParameterDescription(
              name: 'settlementId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['market'] as _iclbg7o9.MarketEndpoint).settlement(
                    session,
                    settlementId: params['settlementId'],
                  ),
        ),
        'settlementForOrder': _is.MethodConnector(
          name: 'settlementForOrder',
          params: {
            'orderId': _is.ParameterDescription(
              name: 'orderId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['market'] as _iclbg7o9.MarketEndpoint)
                  .settlementForOrder(
                    session,
                    orderId: params['orderId'],
                  ),
        ),
        'lots': _is.MethodConnector(
          name: 'lots',
          params: {
            'ownerActorId': _is.ParameterDescription(
              name: 'ownerActorId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'materialCode': _is.ParameterDescription(
              name: 'materialCode',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'material': _is.ParameterDescription(
              name: 'material',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['market'] as _iclbg7o9.MarketEndpoint).lots(
                session,
                ownerActorId: params['ownerActorId'],
                status: params['status'],
                materialCode: params['materialCode'],
                material: params['material'],
                limit: params['limit'],
              ),
        ),
        'lot': _is.MethodConnector(
          name: 'lot',
          params: {
            'lotId': _is.ParameterDescription(
              name: 'lotId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['market'] as _iclbg7o9.MarketEndpoint).lot(
                session,
                lotId: params['lotId'],
              ),
        ),
      },
    );
    connectors['reputation'] = _is.EndpointConnector(
      name: 'reputation',
      endpoint: endpoints['reputation']!,
      methodConnectors: {
        'score': _is.MethodConnector(
          name: 'score',
          params: {
            'actorId': _is.ParameterDescription(
              name: 'actorId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['reputation'] as _iimcg8qa.ReputationEndpoint)
                      .score(
                        session,
                        actorId: params['actorId'],
                      ),
        ),
        'leaderboard': _is.MethodConnector(
          name: 'leaderboard',
          params: {
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['reputation'] as _iimcg8qa.ReputationEndpoint)
                      .leaderboard(
                        session,
                        limit: params['limit'],
                      ),
        ),
      },
    );
  }

  @override
  _is.FutureCallDispatch? get futureCalls {
    return _iwob4wdn.FutureCalls();
  }
}
