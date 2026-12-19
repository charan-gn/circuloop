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

abstract class LedgerEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LedgerEntry._({
    this.id,
    required this.seq,
    required this.msgId,
    required this.type,
    required this.actorId,
    required this.bytes,
    required this.receivedAt,
    required this.status,
    required this.statusCode,
    required this.reasonCode,
    required this.ledgerHash,
  });

  factory LedgerEntry({
    int? id,
    required int seq,
    required String msgId,
    required int type,
    required String actorId,
    required String bytes,
    required DateTime receivedAt,
    required String status,
    required int statusCode,
    required int reasonCode,
    required String ledgerHash,
  }) = _LedgerEntryImpl;

  factory LedgerEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerEntry(
      id: jsonSerialization['id'] as int?,
      seq: jsonSerialization['seq'] as int,
      msgId: jsonSerialization['msgId'] as String,
      type: jsonSerialization['type'] as int,
      actorId: jsonSerialization['actorId'] as String,
      bytes: jsonSerialization['bytes'] as String,
      receivedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['receivedAt'],
      ),
      status: jsonSerialization['status'] as String,
      statusCode: jsonSerialization['statusCode'] as int,
      reasonCode: jsonSerialization['reasonCode'] as int,
      ledgerHash: jsonSerialization['ledgerHash'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int seq;

  String msgId;

  int type;

  String actorId;

  String bytes;

  DateTime receivedAt;

  String status;

  int statusCode;

  int reasonCode;

  String ledgerHash;

  /// Returns a shallow copy of this [LedgerEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LedgerEntry copyWith({
    int? id,
    int? seq,
    String? msgId,
    int? type,
    String? actorId,
    String? bytes,
    DateTime? receivedAt,
    String? status,
    int? statusCode,
    int? reasonCode,
    String? ledgerHash,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerEntry',
      if (id != null) 'id': id,
      'seq': seq,
      'msgId': msgId,
      'type': type,
      'actorId': actorId,
      'bytes': bytes,
      'receivedAt': receivedAt.toJson(),
      'status': status,
      'statusCode': statusCode,
      'reasonCode': reasonCode,
      'ledgerHash': ledgerHash,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerEntry',
      if (id != null) 'id': id,
      'seq': seq,
      'msgId': msgId,
      'type': type,
      'actorId': actorId,
      'bytes': bytes,
      'receivedAt': receivedAt.toJson(),
      'status': status,
      'statusCode': statusCode,
      'reasonCode': reasonCode,
      'ledgerHash': ledgerHash,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LedgerEntryImpl extends LedgerEntry {
  _LedgerEntryImpl({
    int? id,
    required int seq,
    required String msgId,
    required int type,
    required String actorId,
    required String bytes,
    required DateTime receivedAt,
    required String status,
    required int statusCode,
    required int reasonCode,
    required String ledgerHash,
  }) : super._(
         id: id,
         seq: seq,
         msgId: msgId,
         type: type,
         actorId: actorId,
         bytes: bytes,
         receivedAt: receivedAt,
         status: status,
         statusCode: statusCode,
         reasonCode: reasonCode,
         ledgerHash: ledgerHash,
       );

  /// Returns a shallow copy of this [LedgerEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LedgerEntry copyWith({
    Object? id = _Undefined,
    int? seq,
    String? msgId,
    int? type,
    String? actorId,
    String? bytes,
    DateTime? receivedAt,
    String? status,
    int? statusCode,
    int? reasonCode,
    String? ledgerHash,
  }) {
    return LedgerEntry(
      id: id is int? ? id : this.id,
      seq: seq ?? this.seq,
      msgId: msgId ?? this.msgId,
      type: type ?? this.type,
      actorId: actorId ?? this.actorId,
      bytes: bytes ?? this.bytes,
      receivedAt: receivedAt ?? this.receivedAt,
      status: status ?? this.status,
      statusCode: statusCode ?? this.statusCode,
      reasonCode: reasonCode ?? this.reasonCode,
      ledgerHash: ledgerHash ?? this.ledgerHash,
    );
  }
}
