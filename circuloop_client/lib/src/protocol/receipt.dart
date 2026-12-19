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

abstract class Receipt
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Receipt._({
    this.id,
    required this.msgId,
    required this.status,
    required this.reason,
    required this.seq,
    required this.head8,
    required this.type,
    required this.actorId,
    required this.signedBytes,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory Receipt({
    int? id,
    required String msgId,
    required int status,
    required int reason,
    required int seq,
    required String head8,
    required int type,
    required String actorId,
    required String signedBytes,
    DateTime? updatedAt,
  }) = _ReceiptImpl;

  factory Receipt.fromJson(Map<String, dynamic> jsonSerialization) {
    return Receipt(
      id: jsonSerialization['id'] as int?,
      msgId: jsonSerialization['msgId'] as String,
      status: jsonSerialization['status'] as int,
      reason: jsonSerialization['reason'] as int,
      seq: jsonSerialization['seq'] as int,
      head8: jsonSerialization['head8'] as String,
      type: jsonSerialization['type'] as int,
      actorId: jsonSerialization['actorId'] as String,
      signedBytes: jsonSerialization['signedBytes'] as String,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String msgId;

  int status;

  int reason;

  int seq;

  String head8;

  int type;

  String actorId;

  String signedBytes;

  DateTime updatedAt;

  /// Returns a shallow copy of this [Receipt]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Receipt copyWith({
    int? id,
    String? msgId,
    int? status,
    int? reason,
    int? seq,
    String? head8,
    int? type,
    String? actorId,
    String? signedBytes,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Receipt',
      if (id != null) 'id': id,
      'msgId': msgId,
      'status': status,
      'reason': reason,
      'seq': seq,
      'head8': head8,
      'type': type,
      'actorId': actorId,
      'signedBytes': signedBytes,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Receipt',
      if (id != null) 'id': id,
      'msgId': msgId,
      'status': status,
      'reason': reason,
      'seq': seq,
      'head8': head8,
      'type': type,
      'actorId': actorId,
      'signedBytes': signedBytes,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReceiptImpl extends Receipt {
  _ReceiptImpl({
    int? id,
    required String msgId,
    required int status,
    required int reason,
    required int seq,
    required String head8,
    required int type,
    required String actorId,
    required String signedBytes,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         msgId: msgId,
         status: status,
         reason: reason,
         seq: seq,
         head8: head8,
         type: type,
         actorId: actorId,
         signedBytes: signedBytes,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Receipt]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Receipt copyWith({
    Object? id = _Undefined,
    String? msgId,
    int? status,
    int? reason,
    int? seq,
    String? head8,
    int? type,
    String? actorId,
    String? signedBytes,
    DateTime? updatedAt,
  }) {
    return Receipt(
      id: id is int? ? id : this.id,
      msgId: msgId ?? this.msgId,
      status: status ?? this.status,
      reason: reason ?? this.reason,
      seq: seq ?? this.seq,
      head8: head8 ?? this.head8,
      type: type ?? this.type,
      actorId: actorId ?? this.actorId,
      signedBytes: signedBytes ?? this.signedBytes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
