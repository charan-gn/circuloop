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

abstract class Notice
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Notice._({
    this.id,
    required this.kind,
    required this.refId,
    required this.seq,
    required this.qtyG,
    required this.detail,
    required this.toActorId,
    required this.fromActorId,
    required this.signedBytes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Notice({
    int? id,
    required int kind,
    required String refId,
    required int seq,
    required int qtyG,
    required int detail,
    required String toActorId,
    required String fromActorId,
    required String signedBytes,
    DateTime? createdAt,
  }) = _NoticeImpl;

  factory Notice.fromJson(Map<String, dynamic> jsonSerialization) {
    return Notice(
      id: jsonSerialization['id'] as int?,
      kind: jsonSerialization['kind'] as int,
      refId: jsonSerialization['refId'] as String,
      seq: jsonSerialization['seq'] as int,
      qtyG: jsonSerialization['qtyG'] as int,
      detail: jsonSerialization['detail'] as int,
      toActorId: jsonSerialization['toActorId'] as String,
      fromActorId: jsonSerialization['fromActorId'] as String,
      signedBytes: jsonSerialization['signedBytes'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int kind;

  String refId;

  int seq;

  int qtyG;

  int detail;

  String toActorId;

  String fromActorId;

  String signedBytes;

  DateTime createdAt;

  /// Returns a shallow copy of this [Notice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Notice copyWith({
    int? id,
    int? kind,
    String? refId,
    int? seq,
    int? qtyG,
    int? detail,
    String? toActorId,
    String? fromActorId,
    String? signedBytes,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Notice',
      if (id != null) 'id': id,
      'kind': kind,
      'refId': refId,
      'seq': seq,
      'qtyG': qtyG,
      'detail': detail,
      'toActorId': toActorId,
      'fromActorId': fromActorId,
      'signedBytes': signedBytes,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Notice',
      if (id != null) 'id': id,
      'kind': kind,
      'refId': refId,
      'seq': seq,
      'qtyG': qtyG,
      'detail': detail,
      'toActorId': toActorId,
      'fromActorId': fromActorId,
      'signedBytes': signedBytes,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _NoticeImpl extends Notice {
  _NoticeImpl({
    int? id,
    required int kind,
    required String refId,
    required int seq,
    required int qtyG,
    required int detail,
    required String toActorId,
    required String fromActorId,
    required String signedBytes,
    DateTime? createdAt,
  }) : super._(
         id: id,
         kind: kind,
         refId: refId,
         seq: seq,
         qtyG: qtyG,
         detail: detail,
         toActorId: toActorId,
         fromActorId: fromActorId,
         signedBytes: signedBytes,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Notice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Notice copyWith({
    Object? id = _Undefined,
    int? kind,
    String? refId,
    int? seq,
    int? qtyG,
    int? detail,
    String? toActorId,
    String? fromActorId,
    String? signedBytes,
    DateTime? createdAt,
  }) {
    return Notice(
      id: id is int? ? id : this.id,
      kind: kind ?? this.kind,
      refId: refId ?? this.refId,
      seq: seq ?? this.seq,
      qtyG: qtyG ?? this.qtyG,
      detail: detail ?? this.detail,
      toActorId: toActorId ?? this.toActorId,
      fromActorId: fromActorId ?? this.fromActorId,
      signedBytes: signedBytes ?? this.signedBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
