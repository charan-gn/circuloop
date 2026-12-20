/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:circuloop_web_client/src/protocol/listings/listing_view.dart'
    as _i4sihv5a;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'listings/api_exception.dart' as _i5bocc1j;
import 'listings/chat_message_view.dart' as _i815wlej;
import 'listings/chat_thread_view.dart' as _isr2ud30;
import 'listings/listing_draft.dart' as _isn2cauo;
import 'listings/listing_view.dart' as _iioe3cem;
import 'listings/message_draft.dart' as _ius9h8gv;
import 'mesh/mesh_chat_draft.dart' as _i29ap0t9;
import 'mesh/mesh_feed_view.dart' as _imo49tly;
import 'mesh/mesh_relay_rejection.dart' as _ir47m4ai;
import 'mesh/mesh_relay_request.dart' as _i376pmuf;
import 'mesh/mesh_relay_result.dart' as _ij3py2dh;
export 'listings/api_exception.dart';
export 'listings/chat_message_view.dart';
export 'listings/chat_thread_view.dart';
export 'listings/listing_draft.dart';
export 'listings/listing_view.dart';
export 'listings/message_draft.dart';
export 'mesh/mesh_chat_draft.dart';
export 'mesh/mesh_feed_view.dart';
export 'mesh/mesh_relay_rejection.dart';
export 'mesh/mesh_relay_request.dart';
export 'mesh/mesh_relay_result.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_i5bocc1j.ApiException>,
          _isc.getType<_i815wlej.ChatMessageView>,
          _isc.getType<_isr2ud30.ChatThreadView>,
          _isc.getType<_isn2cauo.ListingDraft>,
          _isc.getType<_iioe3cem.ListingView>,
          _isc.getType<_ius9h8gv.MessageDraft>,
          _isc.getType<_i29ap0t9.MeshChatDraft>,
          _isc.getType<_imo49tly.MeshFeedView>,
          _isc.getType<_ir47m4ai.MeshRelayRejection>,
          _isc.getType<_i376pmuf.MeshRelayRequest>,
          _isc.getType<_ij3py2dh.MeshRelayResult>,
          _isc.getType<_i5bocc1j.ApiException?>,
          _isc.getType<_i815wlej.ChatMessageView?>,
          _isc.getType<_isr2ud30.ChatThreadView?>,
          _isc.getType<_isn2cauo.ListingDraft?>,
          _isc.getType<_iioe3cem.ListingView?>,
          _isc.getType<_ius9h8gv.MessageDraft?>,
          _isc.getType<_i29ap0t9.MeshChatDraft?>,
          _isc.getType<_imo49tly.MeshFeedView?>,
          _isc.getType<_ir47m4ai.MeshRelayRejection?>,
          _isc.getType<_i376pmuf.MeshRelayRequest?>,
          _isc.getType<_ij3py2dh.MeshRelayResult?>,
          _isc.getType<List<_i815wlej.ChatMessageView>>,
          _isc.getType<List<_iioe3cem.ListingView>>,
          _isc.getType<List<_isn2cauo.ListingDraft>>,
          _isc.getType<List<_i29ap0t9.MeshChatDraft>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_ir47m4ai.MeshRelayRejection>>,
          _isc.getType<List<_i4sihv5a.ListingView>>,
        ],
        modules: const [],
        classNames: const [
          'ApiException',
          'ChatMessageView',
          'ChatThreadView',
          'ListingDraft',
          'ListingView',
          'MessageDraft',
          'MeshChatDraft',
          'MeshFeedView',
          'MeshRelayRejection',
          'MeshRelayRequest',
          'MeshRelayResult',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i5bocc1j.ApiException) {
      return _i5bocc1j.ApiException.fromJson(data) as T;
    }
    if (t == _i815wlej.ChatMessageView) {
      return _i815wlej.ChatMessageView.fromJson(data) as T;
    }
    if (t == _isr2ud30.ChatThreadView) {
      return _isr2ud30.ChatThreadView.fromJson(data) as T;
    }
    if (t == _isn2cauo.ListingDraft) {
      return _isn2cauo.ListingDraft.fromJson(data) as T;
    }
    if (t == _iioe3cem.ListingView) {
      return _iioe3cem.ListingView.fromJson(data) as T;
    }
    if (t == _ius9h8gv.MessageDraft) {
      return _ius9h8gv.MessageDraft.fromJson(data) as T;
    }
    if (t == _i29ap0t9.MeshChatDraft) {
      return _i29ap0t9.MeshChatDraft.fromJson(data) as T;
    }
    if (t == _imo49tly.MeshFeedView) {
      return _imo49tly.MeshFeedView.fromJson(data) as T;
    }
    if (t == _ir47m4ai.MeshRelayRejection) {
      return _ir47m4ai.MeshRelayRejection.fromJson(data) as T;
    }
    if (t == _i376pmuf.MeshRelayRequest) {
      return _i376pmuf.MeshRelayRequest.fromJson(data) as T;
    }
    if (t == _ij3py2dh.MeshRelayResult) {
      return _ij3py2dh.MeshRelayResult.fromJson(data) as T;
    }
    if (t == _isc.getType<_i5bocc1j.ApiException?>()) {
      return (data != null ? _i5bocc1j.ApiException.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i815wlej.ChatMessageView?>()) {
      return (data != null ? _i815wlej.ChatMessageView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_isr2ud30.ChatThreadView?>()) {
      return (data != null ? _isr2ud30.ChatThreadView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_isn2cauo.ListingDraft?>()) {
      return (data != null ? _isn2cauo.ListingDraft.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iioe3cem.ListingView?>()) {
      return (data != null ? _iioe3cem.ListingView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ius9h8gv.MessageDraft?>()) {
      return (data != null ? _ius9h8gv.MessageDraft.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i29ap0t9.MeshChatDraft?>()) {
      return (data != null ? _i29ap0t9.MeshChatDraft.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_imo49tly.MeshFeedView?>()) {
      return (data != null ? _imo49tly.MeshFeedView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ir47m4ai.MeshRelayRejection?>()) {
      return (data != null ? _ir47m4ai.MeshRelayRejection.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i376pmuf.MeshRelayRequest?>()) {
      return (data != null ? _i376pmuf.MeshRelayRequest.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ij3py2dh.MeshRelayResult?>()) {
      return (data != null ? _ij3py2dh.MeshRelayResult.fromJson(data) : null)
          as T;
    }
    if (t == List<_i815wlej.ChatMessageView>) {
      return (data as List)
              .map((e) => deserialize<_i815wlej.ChatMessageView>(e))
              .toList()
          as T;
    }
    if (t == List<_iioe3cem.ListingView>) {
      return (data as List)
              .map((e) => deserialize<_iioe3cem.ListingView>(e))
              .toList()
          as T;
    }
    if (t == List<_isn2cauo.ListingDraft>) {
      return (data as List)
              .map((e) => deserialize<_isn2cauo.ListingDraft>(e))
              .toList()
          as T;
    }
    if (t == List<_i29ap0t9.MeshChatDraft>) {
      return (data as List)
              .map((e) => deserialize<_i29ap0t9.MeshChatDraft>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ir47m4ai.MeshRelayRejection>) {
      return (data as List)
              .map((e) => deserialize<_ir47m4ai.MeshRelayRejection>(e))
              .toList()
          as T;
    }
    if (t == List<_i4sihv5a.ListingView>) {
      return (data as List)
              .map((e) => deserialize<_i4sihv5a.ListingView>(e))
              .toList()
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i5bocc1j.ApiException => 'ApiException',
      _i815wlej.ChatMessageView => 'ChatMessageView',
      _isr2ud30.ChatThreadView => 'ChatThreadView',
      _isn2cauo.ListingDraft => 'ListingDraft',
      _iioe3cem.ListingView => 'ListingView',
      _ius9h8gv.MessageDraft => 'MessageDraft',
      _i29ap0t9.MeshChatDraft => 'MeshChatDraft',
      _imo49tly.MeshFeedView => 'MeshFeedView',
      _ir47m4ai.MeshRelayRejection => 'MeshRelayRejection',
      _i376pmuf.MeshRelayRequest => 'MeshRelayRequest',
      _ij3py2dh.MeshRelayResult => 'MeshRelayResult',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'circuloop_web.',
        '',
      );
    }

    switch (data) {
      case _i5bocc1j.ApiException():
        return 'ApiException';
      case _i815wlej.ChatMessageView():
        return 'ChatMessageView';
      case _isr2ud30.ChatThreadView():
        return 'ChatThreadView';
      case _isn2cauo.ListingDraft():
        return 'ListingDraft';
      case _iioe3cem.ListingView():
        return 'ListingView';
      case _ius9h8gv.MessageDraft():
        return 'MessageDraft';
      case _i29ap0t9.MeshChatDraft():
        return 'MeshChatDraft';
      case _imo49tly.MeshFeedView():
        return 'MeshFeedView';
      case _ir47m4ai.MeshRelayRejection():
        return 'MeshRelayRejection';
      case _i376pmuf.MeshRelayRequest():
        return 'MeshRelayRequest';
      case _ij3py2dh.MeshRelayResult():
        return 'MeshRelayResult';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ApiException') {
      return deserialize<_i5bocc1j.ApiException>(data['data']);
    }
    if (dataClassName == 'ChatMessageView') {
      return deserialize<_i815wlej.ChatMessageView>(data['data']);
    }
    if (dataClassName == 'ChatThreadView') {
      return deserialize<_isr2ud30.ChatThreadView>(data['data']);
    }
    if (dataClassName == 'ListingDraft') {
      return deserialize<_isn2cauo.ListingDraft>(data['data']);
    }
    if (dataClassName == 'ListingView') {
      return deserialize<_iioe3cem.ListingView>(data['data']);
    }
    if (dataClassName == 'MessageDraft') {
      return deserialize<_ius9h8gv.MessageDraft>(data['data']);
    }
    if (dataClassName == 'MeshChatDraft') {
      return deserialize<_i29ap0t9.MeshChatDraft>(data['data']);
    }
    if (dataClassName == 'MeshFeedView') {
      return deserialize<_imo49tly.MeshFeedView>(data['data']);
    }
    if (dataClassName == 'MeshRelayRejection') {
      return deserialize<_ir47m4ai.MeshRelayRejection>(data['data']);
    }
    if (dataClassName == 'MeshRelayRequest') {
      return deserialize<_i376pmuf.MeshRelayRequest>(data['data']);
    }
    if (dataClassName == 'MeshRelayResult') {
      return deserialize<_ij3py2dh.MeshRelayResult>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  String getModuleName() => 'circuloop_web';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
