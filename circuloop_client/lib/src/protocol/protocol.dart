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
import 'dart:typed_data' as _idt;
import 'package:circuloop_client/src/protocol/collection_holiday.dart'
    as _i105rdm0;
import 'package:circuloop_client/src/protocol/collection_place.dart'
    as _ide65jnc;
import 'package:circuloop_client/src/protocol/lot.dart' as _ikugah37;
import 'package:circuloop_client/src/protocol/receipt.dart' as _iksul4kc;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'actor.dart' as _i9blcxs9;
import 'checkpoint.dart' as _i39ryyqb;
import 'collection_holiday.dart' as _icdc0846;
import 'collection_place.dart' as _iy4ss4r8;
import 'collection_weather.dart' as _it987zet;
import 'ledger_entry.dart' as _ivha9tke;
import 'ledger_exception.dart' as _ieg7yam7;
import 'ledger_head.dart' as _ig3ci86q;
import 'lineage_view.dart' as _is35wmms;
import 'lot.dart' as _iy82bve1;
import 'lot_event.dart' as _i3s4om1g;
import 'notice.dart' as _i8bpb14y;
import 'outbox_message.dart' as _iibogll3;
import 'pending_message.dart' as _itl2a3jk;
import 'receipt.dart' as _iycfxok2;
import 'sync_page.dart' as _i1jk8yqp;
export 'actor.dart';
export 'checkpoint.dart';
export 'collection_holiday.dart';
export 'collection_place.dart';
export 'collection_weather.dart';
export 'ledger_entry.dart';
export 'ledger_exception.dart';
export 'ledger_head.dart';
export 'lineage_view.dart';
export 'lot.dart';
export 'lot_event.dart';
export 'notice.dart';
export 'outbox_message.dart';
export 'pending_message.dart';
export 'receipt.dart';
export 'sync_page.dart';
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
          _isc.getType<_i9blcxs9.Actor>,
          _isc.getType<_i39ryyqb.Checkpoint>,
          _isc.getType<_icdc0846.CollectionHoliday>,
          _isc.getType<_iy4ss4r8.CollectionPlace>,
          _isc.getType<_it987zet.CollectionWeather>,
          _isc.getType<_ivha9tke.LedgerEntry>,
          _isc.getType<_ieg7yam7.LedgerException>,
          _isc.getType<_ig3ci86q.LedgerHead>,
          _isc.getType<_is35wmms.LineageView>,
          _isc.getType<_iy82bve1.Lot>,
          _isc.getType<_i3s4om1g.LotEvent>,
          _isc.getType<_i8bpb14y.Notice>,
          _isc.getType<_iibogll3.OutboxMessage>,
          _isc.getType<_itl2a3jk.PendingMessage>,
          _isc.getType<_iycfxok2.Receipt>,
          _isc.getType<_i1jk8yqp.SyncPage>,
          _isc.getType<_i9blcxs9.Actor?>,
          _isc.getType<_i39ryyqb.Checkpoint?>,
          _isc.getType<_icdc0846.CollectionHoliday?>,
          _isc.getType<_iy4ss4r8.CollectionPlace?>,
          _isc.getType<_it987zet.CollectionWeather?>,
          _isc.getType<_ivha9tke.LedgerEntry?>,
          _isc.getType<_ieg7yam7.LedgerException?>,
          _isc.getType<_ig3ci86q.LedgerHead?>,
          _isc.getType<_is35wmms.LineageView?>,
          _isc.getType<_iy82bve1.Lot?>,
          _isc.getType<_i3s4om1g.LotEvent?>,
          _isc.getType<_i8bpb14y.Notice?>,
          _isc.getType<_iibogll3.OutboxMessage?>,
          _isc.getType<_itl2a3jk.PendingMessage?>,
          _isc.getType<_iycfxok2.Receipt?>,
          _isc.getType<_i1jk8yqp.SyncPage?>,
          _isc.getType<List<_iy82bve1.Lot>>,
          _isc.getType<List<_i3s4om1g.LotEvent>>,
          _isc.getType<List<String>>,
          _isc.getType<List<String>?>,
          _isc.getType<List<_ivha9tke.LedgerEntry>>,
          _isc.getType<List<_ide65jnc.CollectionPlace>>,
          _isc.getType<List<_i105rdm0.CollectionHoliday>>,
          _isc.getType<List<_iksul4kc.Receipt>>,
          _isc.getType<List<_idt.ByteData>>,
          _isc.getType<List<_ikugah37.Lot>>,
        ],
        modules: const [],
        classNames: const [
          'Actor',
          'Checkpoint',
          'CollectionHoliday',
          'CollectionPlace',
          'CollectionWeather',
          'LedgerEntry',
          'LedgerException',
          'LedgerHead',
          'LineageView',
          'Lot',
          'LotEvent',
          'Notice',
          'OutboxMessage',
          'PendingMessage',
          'Receipt',
          'SyncPage',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(dynamic data, [Type? t]) {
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

    if (t == _i9blcxs9.Actor) {
      return _i9blcxs9.Actor.fromJson(data) as T;
    }
    if (t == _i39ryyqb.Checkpoint) {
      return _i39ryyqb.Checkpoint.fromJson(data) as T;
    }
    if (t == _icdc0846.CollectionHoliday) {
      return _icdc0846.CollectionHoliday.fromJson(data) as T;
    }
    if (t == _iy4ss4r8.CollectionPlace) {
      return _iy4ss4r8.CollectionPlace.fromJson(data) as T;
    }
    if (t == _it987zet.CollectionWeather) {
      return _it987zet.CollectionWeather.fromJson(data) as T;
    }
    if (t == _ivha9tke.LedgerEntry) {
      return _ivha9tke.LedgerEntry.fromJson(data) as T;
    }
    if (t == _ieg7yam7.LedgerException) {
      return _ieg7yam7.LedgerException.fromJson(data) as T;
    }
    if (t == _ig3ci86q.LedgerHead) {
      return _ig3ci86q.LedgerHead.fromJson(data) as T;
    }
    if (t == _is35wmms.LineageView) {
      return _is35wmms.LineageView.fromJson(data) as T;
    }
    if (t == _iy82bve1.Lot) {
      return _iy82bve1.Lot.fromJson(data) as T;
    }
    if (t == _i3s4om1g.LotEvent) {
      return _i3s4om1g.LotEvent.fromJson(data) as T;
    }
    if (t == _i8bpb14y.Notice) {
      return _i8bpb14y.Notice.fromJson(data) as T;
    }
    if (t == _iibogll3.OutboxMessage) {
      return _iibogll3.OutboxMessage.fromJson(data) as T;
    }
    if (t == _itl2a3jk.PendingMessage) {
      return _itl2a3jk.PendingMessage.fromJson(data) as T;
    }
    if (t == _iycfxok2.Receipt) {
      return _iycfxok2.Receipt.fromJson(data) as T;
    }
    if (t == _i1jk8yqp.SyncPage) {
      return _i1jk8yqp.SyncPage.fromJson(data) as T;
    }
    if (t == _isc.getType<_i9blcxs9.Actor?>()) {
      return (data != null ? _i9blcxs9.Actor.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i39ryyqb.Checkpoint?>()) {
      return (data != null ? _i39ryyqb.Checkpoint.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icdc0846.CollectionHoliday?>()) {
      return (data != null ? _icdc0846.CollectionHoliday.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iy4ss4r8.CollectionPlace?>()) {
      return (data != null ? _iy4ss4r8.CollectionPlace.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_it987zet.CollectionWeather?>()) {
      return (data != null ? _it987zet.CollectionWeather.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ivha9tke.LedgerEntry?>()) {
      return (data != null ? _ivha9tke.LedgerEntry.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ieg7yam7.LedgerException?>()) {
      return (data != null ? _ieg7yam7.LedgerException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ig3ci86q.LedgerHead?>()) {
      return (data != null ? _ig3ci86q.LedgerHead.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_is35wmms.LineageView?>()) {
      return (data != null ? _is35wmms.LineageView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iy82bve1.Lot?>()) {
      return (data != null ? _iy82bve1.Lot.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i3s4om1g.LotEvent?>()) {
      return (data != null ? _i3s4om1g.LotEvent.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i8bpb14y.Notice?>()) {
      return (data != null ? _i8bpb14y.Notice.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iibogll3.OutboxMessage?>()) {
      return (data != null ? _iibogll3.OutboxMessage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_itl2a3jk.PendingMessage?>()) {
      return (data != null ? _itl2a3jk.PendingMessage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iycfxok2.Receipt?>()) {
      return (data != null ? _iycfxok2.Receipt.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1jk8yqp.SyncPage?>()) {
      return (data != null ? _i1jk8yqp.SyncPage.fromJson(data) : null) as T;
    }
    if (t == List<_iy82bve1.Lot>) {
      return (data as List).map((e) => deserialize<_iy82bve1.Lot>(e)).toList()
          as T;
    }
    if (t == List<_i3s4om1g.LotEvent>) {
      return (data as List)
              .map((e) => deserialize<_i3s4om1g.LotEvent>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _isc.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_ivha9tke.LedgerEntry>) {
      return (data as List)
              .map((e) => deserialize<_ivha9tke.LedgerEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_ide65jnc.CollectionPlace>) {
      return (data as List)
              .map((e) => deserialize<_ide65jnc.CollectionPlace>(e))
              .toList()
          as T;
    }
    if (t == List<_i105rdm0.CollectionHoliday>) {
      return (data as List)
              .map((e) => deserialize<_i105rdm0.CollectionHoliday>(e))
              .toList()
          as T;
    }
    if (t == List<_iksul4kc.Receipt>) {
      return (data as List)
              .map((e) => deserialize<_iksul4kc.Receipt>(e))
              .toList()
          as T;
    }
    if (t == List<_idt.ByteData>) {
      return (data as List).map((e) => deserialize<_idt.ByteData>(e)).toList()
          as T;
    }
    if (t == List<_ikugah37.Lot>) {
      return (data as List).map((e) => deserialize<_ikugah37.Lot>(e)).toList()
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i9blcxs9.Actor => 'Actor',
      _i39ryyqb.Checkpoint => 'Checkpoint',
      _icdc0846.CollectionHoliday => 'CollectionHoliday',
      _iy4ss4r8.CollectionPlace => 'CollectionPlace',
      _it987zet.CollectionWeather => 'CollectionWeather',
      _ivha9tke.LedgerEntry => 'LedgerEntry',
      _ieg7yam7.LedgerException => 'LedgerException',
      _ig3ci86q.LedgerHead => 'LedgerHead',
      _is35wmms.LineageView => 'LineageView',
      _iy82bve1.Lot => 'Lot',
      _i3s4om1g.LotEvent => 'LotEvent',
      _i8bpb14y.Notice => 'Notice',
      _iibogll3.OutboxMessage => 'OutboxMessage',
      _itl2a3jk.PendingMessage => 'PendingMessage',
      _iycfxok2.Receipt => 'Receipt',
      _i1jk8yqp.SyncPage => 'SyncPage',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('circuloop.', '');
    }

    switch (data) {
      case _i9blcxs9.Actor():
        return 'Actor';
      case _i39ryyqb.Checkpoint():
        return 'Checkpoint';
      case _icdc0846.CollectionHoliday():
        return 'CollectionHoliday';
      case _iy4ss4r8.CollectionPlace():
        return 'CollectionPlace';
      case _it987zet.CollectionWeather():
        return 'CollectionWeather';
      case _ivha9tke.LedgerEntry():
        return 'LedgerEntry';
      case _ieg7yam7.LedgerException():
        return 'LedgerException';
      case _ig3ci86q.LedgerHead():
        return 'LedgerHead';
      case _is35wmms.LineageView():
        return 'LineageView';
      case _iy82bve1.Lot():
        return 'Lot';
      case _i3s4om1g.LotEvent():
        return 'LotEvent';
      case _i8bpb14y.Notice():
        return 'Notice';
      case _iibogll3.OutboxMessage():
        return 'OutboxMessage';
      case _itl2a3jk.PendingMessage():
        return 'PendingMessage';
      case _iycfxok2.Receipt():
        return 'Receipt';
      case _i1jk8yqp.SyncPage():
        return 'SyncPage';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Actor') {
      return deserialize<_i9blcxs9.Actor>(data['data']);
    }
    if (dataClassName == 'Checkpoint') {
      return deserialize<_i39ryyqb.Checkpoint>(data['data']);
    }
    if (dataClassName == 'CollectionHoliday') {
      return deserialize<_icdc0846.CollectionHoliday>(data['data']);
    }
    if (dataClassName == 'CollectionPlace') {
      return deserialize<_iy4ss4r8.CollectionPlace>(data['data']);
    }
    if (dataClassName == 'CollectionWeather') {
      return deserialize<_it987zet.CollectionWeather>(data['data']);
    }
    if (dataClassName == 'LedgerEntry') {
      return deserialize<_ivha9tke.LedgerEntry>(data['data']);
    }
    if (dataClassName == 'LedgerException') {
      return deserialize<_ieg7yam7.LedgerException>(data['data']);
    }
    if (dataClassName == 'LedgerHead') {
      return deserialize<_ig3ci86q.LedgerHead>(data['data']);
    }
    if (dataClassName == 'LineageView') {
      return deserialize<_is35wmms.LineageView>(data['data']);
    }
    if (dataClassName == 'Lot') {
      return deserialize<_iy82bve1.Lot>(data['data']);
    }
    if (dataClassName == 'LotEvent') {
      return deserialize<_i3s4om1g.LotEvent>(data['data']);
    }
    if (dataClassName == 'Notice') {
      return deserialize<_i8bpb14y.Notice>(data['data']);
    }
    if (dataClassName == 'OutboxMessage') {
      return deserialize<_iibogll3.OutboxMessage>(data['data']);
    }
    if (dataClassName == 'PendingMessage') {
      return deserialize<_itl2a3jk.PendingMessage>(data['data']);
    }
    if (dataClassName == 'Receipt') {
      return deserialize<_iycfxok2.Receipt>(data['data']);
    }
    if (dataClassName == 'SyncPage') {
      return deserialize<_i1jk8yqp.SyncPage>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  String getModuleName() => 'circuloop';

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
