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
import '../endpoints/ledger_endpoint.dart' as _icwojbcf;
import '../endpoints/lot_endpoint.dart' as _i6hhfich;
export 'future_calls.dart' show ServerpodFutureCallsGetter;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'actor': _i4jybr9d.ActorEndpoint()..initialize(server, 'actor', null),
      'ledger': _icwojbcf.LedgerEndpoint()..initialize(server, 'ledger', null),
      'lot': _i6hhfich.LotEndpoint()..initialize(server, 'lot', null),
    };
    connectors['actor'] = _is.EndpointConnector(
      name: 'actor',
      endpoint: endpoints['actor']!,
      methodConnectors: {
        'register': _is.MethodConnector(
          name: 'register',
          params: {
            'pubkey': _is.ParameterDescription(
              name: 'pubkey',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
            'role': _is.ParameterDescription(
              name: 'role',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['actor'] as _i4jybr9d.ActorEndpoint).register(
                session,
                params['pubkey'],
                params['role'],
              ),
        ),
        'watchNotices': _is.MethodStreamConnector(
          name: 'watchNotices',
          params: {
            'actorId': _is.ParameterDescription(
              name: 'actorId',
              type: _is.getType<_idt.ByteData>(),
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
                params['actorId'],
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
            'message': _is.ParameterDescription(
              name: 'message',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['ledger'] as _icwojbcf.LedgerEndpoint).submit(
                session,
                params['message'],
              ),
        ),
        'submitBatch': _is.MethodConnector(
          name: 'submitBatch',
          params: {
            'messages': _is.ParameterDescription(
              name: 'messages',
              type: _is.getType<List<_idt.ByteData>>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['ledger'] as _icwojbcf.LedgerEndpoint).submitBatch(
                session,
                params['messages'],
              ),
        ),
        'getReceipt': _is.MethodConnector(
          name: 'getReceipt',
          params: {
            'msgId': _is.ParameterDescription(
              name: 'msgId',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['ledger'] as _icwojbcf.LedgerEndpoint).getReceipt(
                session,
                params['msgId'],
              ),
        ),
        'syncSince': _is.MethodConnector(
          name: 'syncSince',
          params: {
            'sinceSeq': _is.ParameterDescription(
              name: 'sinceSeq',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['ledger'] as _icwojbcf.LedgerEndpoint).syncSince(
                session,
                params['sinceSeq'],
                params['limit'],
              ),
        ),
        'latestCheckpoint': _is.MethodConnector(
          name: 'latestCheckpoint',
          params: {},
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['ledger'] as _icwojbcf.LedgerEndpoint)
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
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['lot'] as _i6hhfich.LotEndpoint).getLot(
                session,
                params['lotId'],
              ),
        ),
        'lineage': _is.MethodConnector(
          name: 'lineage',
          params: {
            'lotId': _is.ParameterDescription(
              name: 'lotId',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['lot'] as _i6hhfich.LotEndpoint).lineage(
                session,
                params['lotId'],
              ),
        ),
        'lotsHeldBy': _is.MethodConnector(
          name: 'lotsHeldBy',
          params: {
            'actorId': _is.ParameterDescription(
              name: 'actorId',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['lot'] as _i6hhfich.LotEndpoint).lotsHeldBy(
                session,
                params['actorId'],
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
