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
import 'package:circuloop_web_server/src/generated/listings/listing_draft.dart'
    as _i3hvtwbt;
import 'package:circuloop_web_server/src/generated/listings/message_draft.dart'
    as _ixxdxpkq;
import 'package:circuloop_web_server/src/generated/mesh/mesh_relay_request.dart'
    as _ih56gaol;
import 'package:serverpod/serverpod.dart' as _is;
import '../listings/listings_endpoint.dart' as _irrnqcdl;
import '../mesh/mesh_endpoint.dart' as _ib2zcc83;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'listings': _irrnqcdl.ListingsEndpoint()
        ..initialize(
          server,
          'listings',
          null,
        ),
      'mesh': _ib2zcc83.MeshEndpoint()
        ..initialize(
          server,
          'mesh',
          null,
        ),
    };
    connectors['listings'] = _is.EndpointConnector(
      name: 'listings',
      endpoint: endpoints['listings']!,
      methodConnectors: {
        'list': _is.MethodConnector(
          name: 'list',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['listings'] as _irrnqcdl.ListingsEndpoint)
                  .list(session),
        ),
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'draft': _is.ParameterDescription(
              name: 'draft',
              type: _is.getType<_i3hvtwbt.ListingDraft>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['listings'] as _irrnqcdl.ListingsEndpoint).create(
                    session,
                    params['draft'],
                  ),
        ),
        'messages': _is.MethodConnector(
          name: 'messages',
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
              ) async => (endpoints['listings'] as _irrnqcdl.ListingsEndpoint)
                  .messages(
                    session,
                    params['listingId'],
                  ),
        ),
        'sendMessage': _is.MethodConnector(
          name: 'sendMessage',
          params: {
            'listingId': _is.ParameterDescription(
              name: 'listingId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'draft': _is.ParameterDescription(
              name: 'draft',
              type: _is.getType<_ixxdxpkq.MessageDraft>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['listings'] as _irrnqcdl.ListingsEndpoint)
                  .sendMessage(
                    session,
                    params['listingId'],
                    params['draft'],
                  ),
        ),
      },
    );
    connectors['mesh'] = _is.EndpointConnector(
      name: 'mesh',
      endpoint: endpoints['mesh']!,
      methodConnectors: {
        'feed': _is.MethodConnector(
          name: 'feed',
          params: {
            'since': _is.ParameterDescription(
              name: 'since',
              type: _is.getType<int?>(),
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
              ) async => (endpoints['mesh'] as _ib2zcc83.MeshEndpoint).feed(
                session,
                since: params['since'],
                limit: params['limit'],
              ),
        ),
        'relay': _is.MethodConnector(
          name: 'relay',
          params: {
            'request': _is.ParameterDescription(
              name: 'request',
              type: _is.getType<_ih56gaol.MeshRelayRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['mesh'] as _ib2zcc83.MeshEndpoint).relay(
                session,
                params['request'],
              ),
        ),
      },
    );
  }
}
