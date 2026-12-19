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
import 'package:circuloop_client/src/protocol/protocol.dart' as _im76q030;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'checkpoint_view.dart' as _ibrlns7o;
import 'ledger_entry_view.dart' as _ic8uu0yu;

abstract class LedgerSyncView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LedgerSyncView._({
    required this.entries,
    required this.fromSeq,
    required this.nextSeq,
    required this.headSeq,
    required this.hasMore,
    this.checkpoint,
  });

  factory LedgerSyncView({
    required List<_ic8uu0yu.LedgerEntryView> entries,
    required int fromSeq,
    required int nextSeq,
    required int headSeq,
    required bool hasMore,
    _ibrlns7o.CheckpointView? checkpoint,
  }) = _LedgerSyncViewImpl;

  factory LedgerSyncView.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerSyncView(
      entries: _im76q030.Protocol()
          .deserialize<List<_ic8uu0yu.LedgerEntryView>>(
            jsonSerialization['entries'],
          ),
      fromSeq: jsonSerialization['fromSeq'] as int,
      nextSeq: jsonSerialization['nextSeq'] as int,
      headSeq: jsonSerialization['headSeq'] as int,
      hasMore: _isc.BoolJsonExtension.fromJson(jsonSerialization['hasMore']),
      checkpoint: jsonSerialization['checkpoint'] == null
          ? null
          : _im76q030.Protocol().deserialize<_ibrlns7o.CheckpointView>(
              jsonSerialization['checkpoint'],
            ),
    );
  }

  List<_ic8uu0yu.LedgerEntryView> entries;

  int fromSeq;

  int nextSeq;

  int headSeq;

  bool hasMore;

  _ibrlns7o.CheckpointView? checkpoint;

  /// Returns a shallow copy of this [LedgerSyncView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LedgerSyncView copyWith({
    List<_ic8uu0yu.LedgerEntryView>? entries,
    int? fromSeq,
    int? nextSeq,
    int? headSeq,
    bool? hasMore,
    _ibrlns7o.CheckpointView? checkpoint =
        const _UndefinedLedgerSyncView$checkpoint(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerSyncView',
      'entries': entries.toJson(valueToJson: (v) => v.toJson()),
      'fromSeq': fromSeq,
      'nextSeq': nextSeq,
      'headSeq': headSeq,
      'hasMore': hasMore,
      if (checkpoint != null) 'checkpoint': checkpoint?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerSyncView',
      'entries': entries.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'fromSeq': fromSeq,
      'nextSeq': nextSeq,
      'headSeq': headSeq,
      'hasMore': hasMore,
      if (checkpoint != null) 'checkpoint': checkpoint?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedLedgerSyncView$checkpoint extends _isc.UndefinedSentinel
    implements _ibrlns7o.CheckpointView {
  const _UndefinedLedgerSyncView$checkpoint();
}

class _LedgerSyncViewImpl extends LedgerSyncView {
  _LedgerSyncViewImpl({
    required List<_ic8uu0yu.LedgerEntryView> entries,
    required int fromSeq,
    required int nextSeq,
    required int headSeq,
    required bool hasMore,
    _ibrlns7o.CheckpointView? checkpoint,
  }) : super._(
         entries: entries,
         fromSeq: fromSeq,
         nextSeq: nextSeq,
         headSeq: headSeq,
         hasMore: hasMore,
         checkpoint: checkpoint,
       );

  /// Returns a shallow copy of this [LedgerSyncView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LedgerSyncView copyWith({
    List<_ic8uu0yu.LedgerEntryView>? entries,
    int? fromSeq,
    int? nextSeq,
    int? headSeq,
    bool? hasMore,
    _ibrlns7o.CheckpointView? checkpoint =
        const _UndefinedLedgerSyncView$checkpoint(),
  }) {
    return LedgerSyncView(
      entries: entries ?? this.entries.map((e0) => e0.copyWith()).toList(),
      fromSeq: fromSeq ?? this.fromSeq,
      nextSeq: nextSeq ?? this.nextSeq,
      headSeq: headSeq ?? this.headSeq,
      hasMore: hasMore ?? this.hasMore,
      checkpoint: checkpoint is _isc.UndefinedSentinel
          ? this.checkpoint?.copyWith()
          : checkpoint,
    );
  }
}
