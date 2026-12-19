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
import 'package:circuloop_web_server/src/generated/listings/listing_view.dart'
    as _irn1lwtk;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'listings/api_exception.dart' as _i5bocc1j;
import 'listings/chat_message_view.dart' as _i815wlej;
import 'listings/chat_thread_view.dart' as _isr2ud30;
import 'listings/listing_draft.dart' as _isn2cauo;
import 'listings/listing_view.dart' as _iioe3cem;
import 'listings/message_draft.dart' as _ius9h8gv;
export 'listings/api_exception.dart';
export 'listings/chat_message_view.dart';
export 'listings/chat_thread_view.dart';
export 'listings/listing_draft.dart';
export 'listings/listing_view.dart';
export 'listings/message_draft.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_i5bocc1j.ApiException>,
          _is.getType<_i815wlej.ChatMessageView>,
          _is.getType<_isr2ud30.ChatThreadView>,
          _is.getType<_isn2cauo.ListingDraft>,
          _is.getType<_iioe3cem.ListingView>,
          _is.getType<_ius9h8gv.MessageDraft>,
          _is.getType<_i5bocc1j.ApiException?>,
          _is.getType<_i815wlej.ChatMessageView?>,
          _is.getType<_isr2ud30.ChatThreadView?>,
          _is.getType<_isn2cauo.ListingDraft?>,
          _is.getType<_iioe3cem.ListingView?>,
          _is.getType<_ius9h8gv.MessageDraft?>,
          _is.getType<List<_i815wlej.ChatMessageView>>,
          _is.getType<List<_irn1lwtk.ListingView>>,
        ],
        modules: const [_isp.Protocol.new],
        classNames: const [
          'ApiException',
          'ChatMessageView',
          'ChatThreadView',
          'ListingDraft',
          'ListingView',
          'MessageDraft',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _is.getType<_i5bocc1j.ApiException?>()) {
      return (data != null ? _i5bocc1j.ApiException.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i815wlej.ChatMessageView?>()) {
      return (data != null ? _i815wlej.ChatMessageView.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_isr2ud30.ChatThreadView?>()) {
      return (data != null ? _isr2ud30.ChatThreadView.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_isn2cauo.ListingDraft?>()) {
      return (data != null ? _isn2cauo.ListingDraft.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iioe3cem.ListingView?>()) {
      return (data != null ? _iioe3cem.ListingView.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ius9h8gv.MessageDraft?>()) {
      return (data != null ? _ius9h8gv.MessageDraft.fromJson(data) : null) as T;
    }
    if (t == List<_i815wlej.ChatMessageView>) {
      return (data as List)
              .map((e) => deserialize<_i815wlej.ChatMessageView>(e))
              .toList()
          as T;
    }
    if (t == List<_irn1lwtk.ListingView>) {
      return (data as List)
              .map((e) => deserialize<_irn1lwtk.ListingView>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
    try {
      return _isp.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
