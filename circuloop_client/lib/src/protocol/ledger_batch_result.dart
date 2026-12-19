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
import 'ledger_submit_result.dart' as _i9ny585w;

abstract class LedgerBatchResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LedgerBatchResult._({
    required this.results,
    required this.acceptedCount,
    required this.duplicateCount,
    required this.pendingCount,
    required this.rejectedCount,
    required this.headSeq,
    this.error,
  });

  factory LedgerBatchResult({
    required List<_i9ny585w.LedgerSubmitResult> results,
    required int acceptedCount,
    required int duplicateCount,
    required int pendingCount,
    required int rejectedCount,
    required int headSeq,
    String? error,
  }) = _LedgerBatchResultImpl;

  factory LedgerBatchResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerBatchResult(
      results: _im76q030.Protocol()
          .deserialize<List<_i9ny585w.LedgerSubmitResult>>(
            jsonSerialization['results'],
          ),
      acceptedCount: jsonSerialization['acceptedCount'] as int,
      duplicateCount: jsonSerialization['duplicateCount'] as int,
      pendingCount: jsonSerialization['pendingCount'] as int,
      rejectedCount: jsonSerialization['rejectedCount'] as int,
      headSeq: jsonSerialization['headSeq'] as int,
      error: jsonSerialization['error'] as String?,
    );
  }

  List<_i9ny585w.LedgerSubmitResult> results;

  int acceptedCount;

  int duplicateCount;

  int pendingCount;

  int rejectedCount;

  int headSeq;

  String? error;

  /// Returns a shallow copy of this [LedgerBatchResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LedgerBatchResult copyWith({
    List<_i9ny585w.LedgerSubmitResult>? results,
    int? acceptedCount,
    int? duplicateCount,
    int? pendingCount,
    int? rejectedCount,
    int? headSeq,
    String? error,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerBatchResult',
      'results': results.toJson(valueToJson: (v) => v.toJson()),
      'acceptedCount': acceptedCount,
      'duplicateCount': duplicateCount,
      'pendingCount': pendingCount,
      'rejectedCount': rejectedCount,
      'headSeq': headSeq,
      if (error != null) 'error': error,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerBatchResult',
      'results': results.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'acceptedCount': acceptedCount,
      'duplicateCount': duplicateCount,
      'pendingCount': pendingCount,
      'rejectedCount': rejectedCount,
      'headSeq': headSeq,
      if (error != null) 'error': error,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LedgerBatchResultImpl extends LedgerBatchResult {
  _LedgerBatchResultImpl({
    required List<_i9ny585w.LedgerSubmitResult> results,
    required int acceptedCount,
    required int duplicateCount,
    required int pendingCount,
    required int rejectedCount,
    required int headSeq,
    String? error,
  }) : super._(
         results: results,
         acceptedCount: acceptedCount,
         duplicateCount: duplicateCount,
         pendingCount: pendingCount,
         rejectedCount: rejectedCount,
         headSeq: headSeq,
         error: error,
       );

  /// Returns a shallow copy of this [LedgerBatchResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LedgerBatchResult copyWith({
    List<_i9ny585w.LedgerSubmitResult>? results,
    int? acceptedCount,
    int? duplicateCount,
    int? pendingCount,
    int? rejectedCount,
    int? headSeq,
    Object? error = _Undefined,
  }) {
    return LedgerBatchResult(
      results: results ?? this.results.map((e0) => e0.copyWith()).toList(),
      acceptedCount: acceptedCount ?? this.acceptedCount,
      duplicateCount: duplicateCount ?? this.duplicateCount,
      pendingCount: pendingCount ?? this.pendingCount,
      rejectedCount: rejectedCount ?? this.rejectedCount,
      headSeq: headSeq ?? this.headSeq,
      error: error is String? ? error : this.error,
    );
  }
}
