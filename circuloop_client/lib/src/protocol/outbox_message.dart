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

abstract class OutboxMessage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OutboxMessage._({
    this.id,
    required this.noticeId,
    required this.actorId,
    required this.kind,
    required this.payload,
    bool? delivered,
    DateTime? createdAt,
  }) : delivered = delivered ?? false,
       createdAt = createdAt ?? DateTime.now();

  factory OutboxMessage({
    int? id,
    required int noticeId,
    required String actorId,
    required int kind,
    required String payload,
    bool? delivered,
    DateTime? createdAt,
  }) = _OutboxMessageImpl;

  factory OutboxMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return OutboxMessage(
      id: jsonSerialization['id'] as int?,
      noticeId: jsonSerialization['noticeId'] as int,
      actorId: jsonSerialization['actorId'] as String,
      kind: jsonSerialization['kind'] as int,
      payload: jsonSerialization['payload'] as String,
      delivered: jsonSerialization['delivered'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['delivered']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int noticeId;

  String actorId;

  int kind;

  String payload;

  bool delivered;

  DateTime createdAt;

  /// Returns a shallow copy of this [OutboxMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OutboxMessage copyWith({
    int? id,
    int? noticeId,
    String? actorId,
    int? kind,
    String? payload,
    bool? delivered,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OutboxMessage',
      if (id != null) 'id': id,
      'noticeId': noticeId,
      'actorId': actorId,
      'kind': kind,
      'payload': payload,
      'delivered': delivered,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OutboxMessage',
      if (id != null) 'id': id,
      'noticeId': noticeId,
      'actorId': actorId,
      'kind': kind,
      'payload': payload,
      'delivered': delivered,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OutboxMessageImpl extends OutboxMessage {
  _OutboxMessageImpl({
    int? id,
    required int noticeId,
    required String actorId,
    required int kind,
    required String payload,
    bool? delivered,
    DateTime? createdAt,
  }) : super._(
         id: id,
         noticeId: noticeId,
         actorId: actorId,
         kind: kind,
         payload: payload,
         delivered: delivered,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [OutboxMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OutboxMessage copyWith({
    Object? id = _Undefined,
    int? noticeId,
    String? actorId,
    int? kind,
    String? payload,
    bool? delivered,
    DateTime? createdAt,
  }) {
    return OutboxMessage(
      id: id is int? ? id : this.id,
      noticeId: noticeId ?? this.noticeId,
      actorId: actorId ?? this.actorId,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      delivered: delivered ?? this.delivered,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
