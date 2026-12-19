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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class LedgerHead
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LedgerHead._({this.id, int? seq, required this.headHash, DateTime? updatedAt})
    : seq = seq ?? 0,
      updatedAt = updatedAt ?? DateTime.now();

  factory LedgerHead({
    int? id,
    int? seq,
    required String headHash,
    DateTime? updatedAt,
  }) = _LedgerHeadImpl;

  factory LedgerHead.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerHead(
      id: jsonSerialization['id'] as int?,
      seq: jsonSerialization['seq'] as int?,
      headHash: jsonSerialization['headHash'] as String,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int seq;

  String headHash;

  DateTime updatedAt;

  /// Returns a shallow copy of this [LedgerHead]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LedgerHead copyWith({
    int? id,
    int? seq,
    String? headHash,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerHead',
      if (id != null) 'id': id,
      'seq': seq,
      'headHash': headHash,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerHead',
      if (id != null) 'id': id,
      'seq': seq,
      'headHash': headHash,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LedgerHeadImpl extends LedgerHead {
  _LedgerHeadImpl({
    int? id,
    int? seq,
    required String headHash,
    DateTime? updatedAt,
  }) : super._(id: id, seq: seq, headHash: headHash, updatedAt: updatedAt);

  /// Returns a shallow copy of this [LedgerHead]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LedgerHead copyWith({
    Object? id = _Undefined,
    int? seq,
    String? headHash,
    DateTime? updatedAt,
  }) {
    return LedgerHead(
      id: id is int? ? id : this.id,
      seq: seq ?? this.seq,
      headHash: headHash ?? this.headHash,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
