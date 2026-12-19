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
import 'ledger_entry.dart' as _ivha9tke;

abstract class SyncPage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SyncPage._({
    required this.entries,
    required this.nextSeq,
    required this.headSeq,
    required this.hasMore,
  });

  factory SyncPage({
    required List<_ivha9tke.LedgerEntry> entries,
    required int nextSeq,
    required int headSeq,
    required bool hasMore,
  }) = _SyncPageImpl;

  factory SyncPage.fromJson(Map<String, dynamic> jsonSerialization) {
    return SyncPage(
      entries: _im76q030.Protocol().deserialize<List<_ivha9tke.LedgerEntry>>(
        jsonSerialization['entries'],
      ),
      nextSeq: jsonSerialization['nextSeq'] as int,
      headSeq: jsonSerialization['headSeq'] as int,
      hasMore: _isc.BoolJsonExtension.fromJson(jsonSerialization['hasMore']),
    );
  }

  List<_ivha9tke.LedgerEntry> entries;

  int nextSeq;

  int headSeq;

  bool hasMore;

  /// Returns a shallow copy of this [SyncPage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SyncPage copyWith({
    List<_ivha9tke.LedgerEntry>? entries,
    int? nextSeq,
    int? headSeq,
    bool? hasMore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SyncPage',
      'entries': entries.toJson(valueToJson: (v) => v.toJson()),
      'nextSeq': nextSeq,
      'headSeq': headSeq,
      'hasMore': hasMore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SyncPage',
      'entries': entries.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'nextSeq': nextSeq,
      'headSeq': headSeq,
      'hasMore': hasMore,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SyncPageImpl extends SyncPage {
  _SyncPageImpl({
    required List<_ivha9tke.LedgerEntry> entries,
    required int nextSeq,
    required int headSeq,
    required bool hasMore,
  }) : super._(
         entries: entries,
         nextSeq: nextSeq,
         headSeq: headSeq,
         hasMore: hasMore,
       );

  /// Returns a shallow copy of this [SyncPage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SyncPage copyWith({
    List<_ivha9tke.LedgerEntry>? entries,
    int? nextSeq,
    int? headSeq,
    bool? hasMore,
  }) {
    return SyncPage(
      entries: entries ?? this.entries.map((e0) => e0.copyWith()).toList(),
      nextSeq: nextSeq ?? this.nextSeq,
      headSeq: headSeq ?? this.headSeq,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}
