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
import 'package:circuloop_web_client/src/protocol/listings/chat_message_view.dart'
    as _ipa97xi9;
import 'package:circuloop_web_client/src/protocol/listings/chat_thread_view.dart'
    as _ip36br9w;
import 'package:circuloop_web_client/src/protocol/listings/listing_draft.dart'
    as _ifyx1yfe;
import 'package:circuloop_web_client/src/protocol/listings/listing_view.dart'
    as _i4sihv5a;
import 'package:circuloop_web_client/src/protocol/listings/message_draft.dart'
    as _i29gifgm;
import 'package:circuloop_web_client/src/protocol/mesh/mesh_feed_view.dart'
    as _ieg2ntx4;
import 'package:circuloop_web_client/src/protocol/mesh/mesh_relay_request.dart'
    as _ims7cen8;
import 'package:circuloop_web_client/src/protocol/mesh/mesh_relay_result.dart'
    as _iz229ad3;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Flutter-facing listing board and per-listing chat endpoints.
///
/// Listings and messages are persisted by the Python ledger and relayed across
/// the mesh by connected devices. Serverpod proxies these calls to the ledger
/// so the web app and mesh share one source of truth.
/// {@category Endpoint}
class EndpointListings extends _isc.EndpointRef {
  EndpointListings(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'listings';

  _ida.Future<List<_i4sihv5a.ListingView>> list() =>
      caller.callServerEndpoint<List<_i4sihv5a.ListingView>>(
        'listings',
        'list',
        {},
      );

  _ida.Future<_i4sihv5a.ListingView> create(_ifyx1yfe.ListingDraft draft) =>
      caller.callServerEndpoint<_i4sihv5a.ListingView>(
        'listings',
        'create',
        {'draft': draft},
      );

  _ida.Future<_ip36br9w.ChatThreadView> messages(String listingId) =>
      caller.callServerEndpoint<_ip36br9w.ChatThreadView>(
        'listings',
        'messages',
        {'listingId': listingId},
      );

  _ida.Future<_ipa97xi9.ChatMessageView> sendMessage(
    String listingId,
    _i29gifgm.MessageDraft draft,
  ) => caller.callServerEndpoint<_ipa97xi9.ChatMessageView>(
    'listings',
    'sendMessage',
    {
      'listingId': listingId,
      'draft': draft,
    },
  );
}

/// Flutter-facing mesh feed and relay endpoints.
///
/// The Python ledger owns the mesh feed cursor and idempotent relay batch
/// endpoint. Serverpod proxies both calls so connected apps and mesh devices
/// share the same source of truth.
/// {@category Endpoint}
class EndpointMesh extends _isc.EndpointRef {
  EndpointMesh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'mesh';

  _ida.Future<_ieg2ntx4.MeshFeedView> feed({
    int? since,
    int? limit,
  }) => caller.callServerEndpoint<_ieg2ntx4.MeshFeedView>(
    'mesh',
    'feed',
    {
      'since': since,
      'limit': limit,
    },
  );

  _ida.Future<_iz229ad3.MeshRelayResult> relay(
    _ims7cen8.MeshRelayRequest request,
  ) => caller.callServerEndpoint<_iz229ad3.MeshRelayResult>(
    'mesh',
    'relay',
    {'request': request},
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

  late final EndpointListings listings = EndpointListings(this);

  late final EndpointMesh mesh = EndpointMesh(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'listings': listings,
    'mesh': mesh,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
