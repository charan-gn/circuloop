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
import 'package:circuloop_client/src/protocol/actor.dart' as _ihg4l9dm;
import 'package:circuloop_client/src/protocol/checkpoint.dart' as _i0du5yk9;
import 'package:circuloop_client/src/protocol/collection_holiday.dart'
    as _i105rdm0;
import 'package:circuloop_client/src/protocol/collection_place.dart'
    as _ide65jnc;
import 'package:circuloop_client/src/protocol/collection_weather.dart'
    as _i9pi4m7s;
import 'package:circuloop_client/src/protocol/lineage_view.dart' as _i16efin7;
import 'package:circuloop_client/src/protocol/lot.dart' as _ikugah37;
import 'package:circuloop_client/src/protocol/notice.dart' as _iv1e0crd;
import 'package:circuloop_client/src/protocol/receipt.dart' as _iksul4kc;
import 'package:circuloop_client/src/protocol/sync_page.dart' as _i0yyl43j;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Actor registration and the per-actor notice stream.
/// {@category Endpoint}
class EndpointActor extends _isc.EndpointRef {
  EndpointActor(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'actor';

  /// Registers a 33-byte compressed P-256 public key with one of the roles
  /// `generator`, `collector`, `processor`, `recycler`, `repairer`,
  /// `remanufacturer` or `municipal`. Idempotent for the same key and role.
  _ida.Future<_ihg4l9dm.Actor> register(_idt.ByteData pubkey, String role) =>
      caller.callServerEndpoint<_ihg4l9dm.Actor>('actor', 'register', {
        'pubkey': pubkey,
        'role': role,
      });

  /// Streams signed notices addressed to `actorId` (8 bytes).
  _ida.Stream<_iv1e0crd.Notice> watchNotices(_idt.ByteData actorId) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_iv1e0crd.Notice>,
        _iv1e0crd.Notice
      >('actor', 'watchNotices', {'actorId': actorId}, {});
}

/// External planning information. These queries never modify ledger lots.
/// {@category Endpoint}
class EndpointCollectionReference extends _isc.EndpointRef {
  EndpointCollectionReference(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'collectionReference';

  _ida.Future<_i9pi4m7s.CollectionWeather> weather(
    double latitude,
    double longitude,
  ) => caller.callServerEndpoint<_i9pi4m7s.CollectionWeather>(
    'collectionReference',
    'weather',
    {'latitude': latitude, 'longitude': longitude},
  );

  _ida.Future<List<_ide65jnc.CollectionPlace>> searchPlaces(String query) =>
      caller.callServerEndpoint<List<_ide65jnc.CollectionPlace>>(
        'collectionReference',
        'searchPlaces',
        {'query': query},
      );

  _ida.Future<List<_i105rdm0.CollectionHoliday>> holidays(
    String countryCode,
    int year,
  ) => caller.callServerEndpoint<List<_i105rdm0.CollectionHoliday>>(
    'collectionReference',
    'holidays',
    {'countryCode': countryCode, 'year': year},
  );
}

/// Write/read API for the CircuLoop Part A ledger.
/// {@category Endpoint}
class EndpointLedger extends _isc.EndpointRef {
  EndpointLedger(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'ledger';

  /// Submits one signed wire message (at most 198 bytes) and returns its
  /// signed receipt.
  _ida.Future<_iksul4kc.Receipt> submit(_idt.ByteData message) =>
      caller.callServerEndpoint<_iksul4kc.Receipt>('ledger', 'submit', {
        'message': message,
      });

  /// Submits up to 64 messages in order. Throws a `LedgerException` with code
  /// `batch_too_large` when given more than 64 messages.
  _ida.Future<List<_iksul4kc.Receipt>> submitBatch(
    List<_idt.ByteData> messages,
  ) => caller.callServerEndpoint<List<_iksul4kc.Receipt>>(
    'ledger',
    'submitBatch',
    {'messages': messages},
  );

  /// Returns the stored receipt for a 12-byte message id, or null.
  _ida.Future<_iksul4kc.Receipt?> getReceipt(_idt.ByteData msgId) =>
      caller.callServerEndpoint<_iksul4kc.Receipt?>('ledger', 'getReceipt', {
        'msgId': msgId,
      });

  /// Returns ledger entries with `seq > sinceSeq` (ascending, limit 1..500).
  _ida.Future<_i0yyl43j.SyncPage> syncSince(int sinceSeq, int limit) =>
      caller.callServerEndpoint<_i0yyl43j.SyncPage>('ledger', 'syncSince', {
        'sinceSeq': sinceSeq,
        'limit': limit,
      });

  /// Returns the newest signed checkpoint, creating one for any uncovered
  /// ledger entries first.
  _ida.Future<_i0du5yk9.Checkpoint> latestCheckpoint() =>
      caller.callServerEndpoint<_i0du5yk9.Checkpoint>(
        'ledger',
        'latestCheckpoint',
        {},
      );
}

/// Read-only lot queries for Part A.
/// {@category Endpoint}
class EndpointLot extends _isc.EndpointRef {
  EndpointLot(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'lot';

  /// Returns the current state of a lot (12-byte lot id), or null.
  _ida.Future<_ikugah37.Lot?> getLot(_idt.ByteData lotId) => caller
      .callServerEndpoint<_ikugah37.Lot?>('lot', 'getLot', {'lotId': lotId});

  /// Returns the full lineage (ancestors, descendants, events) of a lot.
  _ida.Future<_i16efin7.LineageView> lineage(_idt.ByteData lotId) =>
      caller.callServerEndpoint<_i16efin7.LineageView>('lot', 'lineage', {
        'lotId': lotId,
      });

  /// Returns the lots currently held by an actor (8-byte actor id).
  _ida.Future<List<_ikugah37.Lot>> lotsHeldBy(_idt.ByteData actorId) =>
      caller.callServerEndpoint<List<_ikugah37.Lot>>('lot', 'lotsHeldBy', {
        'actorId': actorId,
      });
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(_isc.MethodCallContext, Object, StackTrace)? onFailedCall,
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

  late final EndpointCollectionReference collectionReference =
      EndpointCollectionReference(this);

  late final EndpointLedger ledger = EndpointLedger(this);

  late final EndpointLot lot = EndpointLot(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'actor': actor,
    'collectionReference': collectionReference,
    'ledger': ledger,
    'lot': lot,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
