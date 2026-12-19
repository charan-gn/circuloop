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
import 'package:circuloop_client/src/protocol/actor_view.dart' as _inff25rc;
import 'package:circuloop_client/src/protocol/credit_event_view.dart'
    as _i7rrtsw6;
import 'package:circuloop_client/src/protocol/dispute_view.dart' as _i3q8p5d9;
import 'package:circuloop_client/src/protocol/listing_view.dart' as _iq2fhem4;
import 'package:circuloop_client/src/protocol/lot_view.dart' as _idnya17a;
import 'package:circuloop_client/src/protocol/order_view.dart' as _it6hdvvh;
import 'package:circuloop_client/src/protocol/price_table_view.dart'
    as _i2i6mhpy;
import 'package:circuloop_client/src/protocol/reputation_view.dart'
    as _iffs58ew;
import 'package:circuloop_client/src/protocol/settlement_view.dart'
    as _i4n5ojyn;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'actor_view.dart' as _ijjn7xvl;
import 'checkpoint_view.dart' as _ibrlns7o;
import 'credit_balance_view.dart' as _irdsd0su;
import 'credit_bucket_view.dart' as _ic4lgga2;
import 'credit_event_view.dart' as _ic1w83dz;
import 'dispute_view.dart' as _i11r911s;
import 'ledger_batch_result.dart' as _ifm6v5ei;
import 'ledger_entry_view.dart' as _ic8uu0yu;
import 'ledger_submit_result.dart' as _i9ny585w;
import 'ledger_sync_view.dart' as _iq01kik3;
import 'listing_view.dart' as _ijuym7ok;
import 'lot_event_view.dart' as _i6t42ptp;
import 'lot_lineage_view.dart' as _idiqfb8q;
import 'lot_view.dart' as _ikximyxz;
import 'notice_view.dart' as _ijynz8yy;
import 'order_view.dart' as _ix420ulg;
import 'price_table_view.dart' as _ir6muodd;
import 'receipt_view.dart' as _izz067j9;
import 'reputation_view.dart' as _iq9tm3y7;
import 'settlement_view.dart' as _irwr8fjw;
import 'vesting_view.dart' as _i1mds0oa;
export 'actor_view.dart';
export 'checkpoint_view.dart';
export 'credit_balance_view.dart';
export 'credit_bucket_view.dart';
export 'credit_event_view.dart';
export 'dispute_view.dart';
export 'ledger_batch_result.dart';
export 'ledger_entry_view.dart';
export 'ledger_submit_result.dart';
export 'ledger_sync_view.dart';
export 'listing_view.dart';
export 'lot_event_view.dart';
export 'lot_lineage_view.dart';
export 'lot_view.dart';
export 'notice_view.dart';
export 'order_view.dart';
export 'price_table_view.dart';
export 'receipt_view.dart';
export 'reputation_view.dart';
export 'settlement_view.dart';
export 'vesting_view.dart';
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
          _isc.getType<_ijjn7xvl.ActorView>,
          _isc.getType<_ibrlns7o.CheckpointView>,
          _isc.getType<_irdsd0su.CreditBalanceView>,
          _isc.getType<_ic4lgga2.CreditBucketView>,
          _isc.getType<_ic1w83dz.CreditEventView>,
          _isc.getType<_i11r911s.DisputeView>,
          _isc.getType<_ifm6v5ei.LedgerBatchResult>,
          _isc.getType<_ic8uu0yu.LedgerEntryView>,
          _isc.getType<_i9ny585w.LedgerSubmitResult>,
          _isc.getType<_iq01kik3.LedgerSyncView>,
          _isc.getType<_ijuym7ok.ListingView>,
          _isc.getType<_i6t42ptp.LotEventView>,
          _isc.getType<_idiqfb8q.LotLineageView>,
          _isc.getType<_ikximyxz.LotView>,
          _isc.getType<_ijynz8yy.NoticeView>,
          _isc.getType<_ix420ulg.OrderView>,
          _isc.getType<_ir6muodd.PriceTableView>,
          _isc.getType<_izz067j9.ReceiptView>,
          _isc.getType<_iq9tm3y7.ReputationView>,
          _isc.getType<_irwr8fjw.SettlementView>,
          _isc.getType<_i1mds0oa.VestingView>,
          _isc.getType<_ijjn7xvl.ActorView?>,
          _isc.getType<_ibrlns7o.CheckpointView?>,
          _isc.getType<_irdsd0su.CreditBalanceView?>,
          _isc.getType<_ic4lgga2.CreditBucketView?>,
          _isc.getType<_ic1w83dz.CreditEventView?>,
          _isc.getType<_i11r911s.DisputeView?>,
          _isc.getType<_ifm6v5ei.LedgerBatchResult?>,
          _isc.getType<_ic8uu0yu.LedgerEntryView?>,
          _isc.getType<_i9ny585w.LedgerSubmitResult?>,
          _isc.getType<_iq01kik3.LedgerSyncView?>,
          _isc.getType<_ijuym7ok.ListingView?>,
          _isc.getType<_i6t42ptp.LotEventView?>,
          _isc.getType<_idiqfb8q.LotLineageView?>,
          _isc.getType<_ikximyxz.LotView?>,
          _isc.getType<_ijynz8yy.NoticeView?>,
          _isc.getType<_ix420ulg.OrderView?>,
          _isc.getType<_ir6muodd.PriceTableView?>,
          _isc.getType<_izz067j9.ReceiptView?>,
          _isc.getType<_iq9tm3y7.ReputationView?>,
          _isc.getType<_irwr8fjw.SettlementView?>,
          _isc.getType<_i1mds0oa.VestingView?>,
          _isc.getType<List<_i9ny585w.LedgerSubmitResult>>,
          _isc.getType<List<int>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_ic8uu0yu.LedgerEntryView>>,
          _isc.getType<List<_ikximyxz.LotView>>,
          _isc.getType<List<_i6t42ptp.LotEventView>>,
          _isc.getType<List<_ic4lgga2.CreditBucketView>>,
          _isc.getType<List<_inff25rc.ActorView>>,
          _isc.getType<List<_i7rrtsw6.CreditEventView>>,
          _isc.getType<List<_i3q8p5d9.DisputeView>>,
          _isc.getType<List<_idt.ByteData>>,
          _isc.getType<List<_idnya17a.LotView>>,
          _isc.getType<List<_iq2fhem4.ListingView>>,
          _isc.getType<List<_it6hdvvh.OrderView>>,
          _isc.getType<List<_i2i6mhpy.PriceTableView>>,
          _isc.getType<List<_i4n5ojyn.SettlementView>>,
          _isc.getType<List<_iffs58ew.ReputationView>>,
        ],
        modules: const [],
        classNames: const [
          'ActorView',
          'CheckpointView',
          'CreditBalanceView',
          'CreditBucketView',
          'CreditEventView',
          'DisputeView',
          'LedgerBatchResult',
          'LedgerEntryView',
          'LedgerSubmitResult',
          'LedgerSyncView',
          'ListingView',
          'LotEventView',
          'LotLineageView',
          'LotView',
          'NoticeView',
          'OrderView',
          'PriceTableView',
          'ReceiptView',
          'ReputationView',
          'SettlementView',
          'VestingView',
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

    if (t == _ijjn7xvl.ActorView) {
      return _ijjn7xvl.ActorView.fromJson(data) as T;
    }
    if (t == _ibrlns7o.CheckpointView) {
      return _ibrlns7o.CheckpointView.fromJson(data) as T;
    }
    if (t == _irdsd0su.CreditBalanceView) {
      return _irdsd0su.CreditBalanceView.fromJson(data) as T;
    }
    if (t == _ic4lgga2.CreditBucketView) {
      return _ic4lgga2.CreditBucketView.fromJson(data) as T;
    }
    if (t == _ic1w83dz.CreditEventView) {
      return _ic1w83dz.CreditEventView.fromJson(data) as T;
    }
    if (t == _i11r911s.DisputeView) {
      return _i11r911s.DisputeView.fromJson(data) as T;
    }
    if (t == _ifm6v5ei.LedgerBatchResult) {
      return _ifm6v5ei.LedgerBatchResult.fromJson(data) as T;
    }
    if (t == _ic8uu0yu.LedgerEntryView) {
      return _ic8uu0yu.LedgerEntryView.fromJson(data) as T;
    }
    if (t == _i9ny585w.LedgerSubmitResult) {
      return _i9ny585w.LedgerSubmitResult.fromJson(data) as T;
    }
    if (t == _iq01kik3.LedgerSyncView) {
      return _iq01kik3.LedgerSyncView.fromJson(data) as T;
    }
    if (t == _ijuym7ok.ListingView) {
      return _ijuym7ok.ListingView.fromJson(data) as T;
    }
    if (t == _i6t42ptp.LotEventView) {
      return _i6t42ptp.LotEventView.fromJson(data) as T;
    }
    if (t == _idiqfb8q.LotLineageView) {
      return _idiqfb8q.LotLineageView.fromJson(data) as T;
    }
    if (t == _ikximyxz.LotView) {
      return _ikximyxz.LotView.fromJson(data) as T;
    }
    if (t == _ijynz8yy.NoticeView) {
      return _ijynz8yy.NoticeView.fromJson(data) as T;
    }
    if (t == _ix420ulg.OrderView) {
      return _ix420ulg.OrderView.fromJson(data) as T;
    }
    if (t == _ir6muodd.PriceTableView) {
      return _ir6muodd.PriceTableView.fromJson(data) as T;
    }
    if (t == _izz067j9.ReceiptView) {
      return _izz067j9.ReceiptView.fromJson(data) as T;
    }
    if (t == _iq9tm3y7.ReputationView) {
      return _iq9tm3y7.ReputationView.fromJson(data) as T;
    }
    if (t == _irwr8fjw.SettlementView) {
      return _irwr8fjw.SettlementView.fromJson(data) as T;
    }
    if (t == _i1mds0oa.VestingView) {
      return _i1mds0oa.VestingView.fromJson(data) as T;
    }
    if (t == _isc.getType<_ijjn7xvl.ActorView?>()) {
      return (data != null ? _ijjn7xvl.ActorView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ibrlns7o.CheckpointView?>()) {
      return (data != null ? _ibrlns7o.CheckpointView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_irdsd0su.CreditBalanceView?>()) {
      return (data != null ? _irdsd0su.CreditBalanceView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ic4lgga2.CreditBucketView?>()) {
      return (data != null ? _ic4lgga2.CreditBucketView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ic1w83dz.CreditEventView?>()) {
      return (data != null ? _ic1w83dz.CreditEventView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i11r911s.DisputeView?>()) {
      return (data != null ? _i11r911s.DisputeView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifm6v5ei.LedgerBatchResult?>()) {
      return (data != null ? _ifm6v5ei.LedgerBatchResult.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ic8uu0yu.LedgerEntryView?>()) {
      return (data != null ? _ic8uu0yu.LedgerEntryView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9ny585w.LedgerSubmitResult?>()) {
      return (data != null ? _i9ny585w.LedgerSubmitResult.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iq01kik3.LedgerSyncView?>()) {
      return (data != null ? _iq01kik3.LedgerSyncView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ijuym7ok.ListingView?>()) {
      return (data != null ? _ijuym7ok.ListingView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i6t42ptp.LotEventView?>()) {
      return (data != null ? _i6t42ptp.LotEventView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_idiqfb8q.LotLineageView?>()) {
      return (data != null ? _idiqfb8q.LotLineageView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ikximyxz.LotView?>()) {
      return (data != null ? _ikximyxz.LotView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ijynz8yy.NoticeView?>()) {
      return (data != null ? _ijynz8yy.NoticeView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ix420ulg.OrderView?>()) {
      return (data != null ? _ix420ulg.OrderView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ir6muodd.PriceTableView?>()) {
      return (data != null ? _ir6muodd.PriceTableView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izz067j9.ReceiptView?>()) {
      return (data != null ? _izz067j9.ReceiptView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iq9tm3y7.ReputationView?>()) {
      return (data != null ? _iq9tm3y7.ReputationView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_irwr8fjw.SettlementView?>()) {
      return (data != null ? _irwr8fjw.SettlementView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1mds0oa.VestingView?>()) {
      return (data != null ? _i1mds0oa.VestingView.fromJson(data) : null) as T;
    }
    if (t == List<_i9ny585w.LedgerSubmitResult>) {
      return (data as List)
              .map((e) => deserialize<_i9ny585w.LedgerSubmitResult>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ic8uu0yu.LedgerEntryView>) {
      return (data as List)
              .map((e) => deserialize<_ic8uu0yu.LedgerEntryView>(e))
              .toList()
          as T;
    }
    if (t == List<_ikximyxz.LotView>) {
      return (data as List)
              .map((e) => deserialize<_ikximyxz.LotView>(e))
              .toList()
          as T;
    }
    if (t == List<_i6t42ptp.LotEventView>) {
      return (data as List)
              .map((e) => deserialize<_i6t42ptp.LotEventView>(e))
              .toList()
          as T;
    }
    if (t == List<_ic4lgga2.CreditBucketView>) {
      return (data as List)
              .map((e) => deserialize<_ic4lgga2.CreditBucketView>(e))
              .toList()
          as T;
    }
    if (t == List<_inff25rc.ActorView>) {
      return (data as List)
              .map((e) => deserialize<_inff25rc.ActorView>(e))
              .toList()
          as T;
    }
    if (t == List<_i7rrtsw6.CreditEventView>) {
      return (data as List)
              .map((e) => deserialize<_i7rrtsw6.CreditEventView>(e))
              .toList()
          as T;
    }
    if (t == List<_i3q8p5d9.DisputeView>) {
      return (data as List)
              .map((e) => deserialize<_i3q8p5d9.DisputeView>(e))
              .toList()
          as T;
    }
    if (t == List<_idt.ByteData>) {
      return (data as List).map((e) => deserialize<_idt.ByteData>(e)).toList()
          as T;
    }
    if (t == List<_idnya17a.LotView>) {
      return (data as List)
              .map((e) => deserialize<_idnya17a.LotView>(e))
              .toList()
          as T;
    }
    if (t == List<_iq2fhem4.ListingView>) {
      return (data as List)
              .map((e) => deserialize<_iq2fhem4.ListingView>(e))
              .toList()
          as T;
    }
    if (t == List<_it6hdvvh.OrderView>) {
      return (data as List)
              .map((e) => deserialize<_it6hdvvh.OrderView>(e))
              .toList()
          as T;
    }
    if (t == List<_i2i6mhpy.PriceTableView>) {
      return (data as List)
              .map((e) => deserialize<_i2i6mhpy.PriceTableView>(e))
              .toList()
          as T;
    }
    if (t == List<_i4n5ojyn.SettlementView>) {
      return (data as List)
              .map((e) => deserialize<_i4n5ojyn.SettlementView>(e))
              .toList()
          as T;
    }
    if (t == List<_iffs58ew.ReputationView>) {
      return (data as List)
              .map((e) => deserialize<_iffs58ew.ReputationView>(e))
              .toList()
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ijjn7xvl.ActorView => 'ActorView',
      _ibrlns7o.CheckpointView => 'CheckpointView',
      _irdsd0su.CreditBalanceView => 'CreditBalanceView',
      _ic4lgga2.CreditBucketView => 'CreditBucketView',
      _ic1w83dz.CreditEventView => 'CreditEventView',
      _i11r911s.DisputeView => 'DisputeView',
      _ifm6v5ei.LedgerBatchResult => 'LedgerBatchResult',
      _ic8uu0yu.LedgerEntryView => 'LedgerEntryView',
      _i9ny585w.LedgerSubmitResult => 'LedgerSubmitResult',
      _iq01kik3.LedgerSyncView => 'LedgerSyncView',
      _ijuym7ok.ListingView => 'ListingView',
      _i6t42ptp.LotEventView => 'LotEventView',
      _idiqfb8q.LotLineageView => 'LotLineageView',
      _ikximyxz.LotView => 'LotView',
      _ijynz8yy.NoticeView => 'NoticeView',
      _ix420ulg.OrderView => 'OrderView',
      _ir6muodd.PriceTableView => 'PriceTableView',
      _izz067j9.ReceiptView => 'ReceiptView',
      _iq9tm3y7.ReputationView => 'ReputationView',
      _irwr8fjw.SettlementView => 'SettlementView',
      _i1mds0oa.VestingView => 'VestingView',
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
      case _ijjn7xvl.ActorView():
        return 'ActorView';
      case _ibrlns7o.CheckpointView():
        return 'CheckpointView';
      case _irdsd0su.CreditBalanceView():
        return 'CreditBalanceView';
      case _ic4lgga2.CreditBucketView():
        return 'CreditBucketView';
      case _ic1w83dz.CreditEventView():
        return 'CreditEventView';
      case _i11r911s.DisputeView():
        return 'DisputeView';
      case _ifm6v5ei.LedgerBatchResult():
        return 'LedgerBatchResult';
      case _ic8uu0yu.LedgerEntryView():
        return 'LedgerEntryView';
      case _i9ny585w.LedgerSubmitResult():
        return 'LedgerSubmitResult';
      case _iq01kik3.LedgerSyncView():
        return 'LedgerSyncView';
      case _ijuym7ok.ListingView():
        return 'ListingView';
      case _i6t42ptp.LotEventView():
        return 'LotEventView';
      case _idiqfb8q.LotLineageView():
        return 'LotLineageView';
      case _ikximyxz.LotView():
        return 'LotView';
      case _ijynz8yy.NoticeView():
        return 'NoticeView';
      case _ix420ulg.OrderView():
        return 'OrderView';
      case _ir6muodd.PriceTableView():
        return 'PriceTableView';
      case _izz067j9.ReceiptView():
        return 'ReceiptView';
      case _iq9tm3y7.ReputationView():
        return 'ReputationView';
      case _irwr8fjw.SettlementView():
        return 'SettlementView';
      case _i1mds0oa.VestingView():
        return 'VestingView';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ActorView') {
      return deserialize<_ijjn7xvl.ActorView>(data['data']);
    }
    if (dataClassName == 'CheckpointView') {
      return deserialize<_ibrlns7o.CheckpointView>(data['data']);
    }
    if (dataClassName == 'CreditBalanceView') {
      return deserialize<_irdsd0su.CreditBalanceView>(data['data']);
    }
    if (dataClassName == 'CreditBucketView') {
      return deserialize<_ic4lgga2.CreditBucketView>(data['data']);
    }
    if (dataClassName == 'CreditEventView') {
      return deserialize<_ic1w83dz.CreditEventView>(data['data']);
    }
    if (dataClassName == 'DisputeView') {
      return deserialize<_i11r911s.DisputeView>(data['data']);
    }
    if (dataClassName == 'LedgerBatchResult') {
      return deserialize<_ifm6v5ei.LedgerBatchResult>(data['data']);
    }
    if (dataClassName == 'LedgerEntryView') {
      return deserialize<_ic8uu0yu.LedgerEntryView>(data['data']);
    }
    if (dataClassName == 'LedgerSubmitResult') {
      return deserialize<_i9ny585w.LedgerSubmitResult>(data['data']);
    }
    if (dataClassName == 'LedgerSyncView') {
      return deserialize<_iq01kik3.LedgerSyncView>(data['data']);
    }
    if (dataClassName == 'ListingView') {
      return deserialize<_ijuym7ok.ListingView>(data['data']);
    }
    if (dataClassName == 'LotEventView') {
      return deserialize<_i6t42ptp.LotEventView>(data['data']);
    }
    if (dataClassName == 'LotLineageView') {
      return deserialize<_idiqfb8q.LotLineageView>(data['data']);
    }
    if (dataClassName == 'LotView') {
      return deserialize<_ikximyxz.LotView>(data['data']);
    }
    if (dataClassName == 'NoticeView') {
      return deserialize<_ijynz8yy.NoticeView>(data['data']);
    }
    if (dataClassName == 'OrderView') {
      return deserialize<_ix420ulg.OrderView>(data['data']);
    }
    if (dataClassName == 'PriceTableView') {
      return deserialize<_ir6muodd.PriceTableView>(data['data']);
    }
    if (dataClassName == 'ReceiptView') {
      return deserialize<_izz067j9.ReceiptView>(data['data']);
    }
    if (dataClassName == 'ReputationView') {
      return deserialize<_iq9tm3y7.ReputationView>(data['data']);
    }
    if (dataClassName == 'SettlementView') {
      return deserialize<_irwr8fjw.SettlementView>(data['data']);
    }
    if (dataClassName == 'VestingView') {
      return deserialize<_i1mds0oa.VestingView>(data['data']);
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
