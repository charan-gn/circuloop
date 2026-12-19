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

abstract class PendingMessage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PendingMessage._({
    this.id,
    required this.msgId,
    required this.missingDependency,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : retryCount = retryCount ?? 0,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory PendingMessage({
    int? id,
    required String msgId,
    required String missingDependency,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _PendingMessageImpl;

  factory PendingMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return PendingMessage(
      id: jsonSerialization['id'] as int?,
      msgId: jsonSerialization['msgId'] as String,
      missingDependency: jsonSerialization['missingDependency'] as String,
      retryCount: jsonSerialization['retryCount'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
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

  String missingDependency;

  int retryCount;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [PendingMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PendingMessage copyWith({
    int? id,
    String? msgId,
    String? missingDependency,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PendingMessage',
      if (id != null) 'id': id,
      'msgId': msgId,
      'missingDependency': missingDependency,
      'retryCount': retryCount,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PendingMessage',
      if (id != null) 'id': id,
      'msgId': msgId,
      'missingDependency': missingDependency,
      'retryCount': retryCount,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PendingMessageImpl extends PendingMessage {
  _PendingMessageImpl({
    int? id,
    required String msgId,
    required String missingDependency,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         msgId: msgId,
         missingDependency: missingDependency,
         retryCount: retryCount,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [PendingMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PendingMessage copyWith({
    Object? id = _Undefined,
    String? msgId,
    String? missingDependency,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PendingMessage(
      id: id is int? ? id : this.id,
      msgId: msgId ?? this.msgId,
      missingDependency: missingDependency ?? this.missingDependency,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
