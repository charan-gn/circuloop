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

abstract class Actor
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Actor._({
    this.id,
    required this.actorId,
    required this.pubkey,
    required this.role,
    String? status,
    DateTime? registeredAt,
  }) : status = status ?? 'active',
       registeredAt = registeredAt ?? DateTime.now();

  factory Actor({
    int? id,
    required String actorId,
    required String pubkey,
    required String role,
    String? status,
    DateTime? registeredAt,
  }) = _ActorImpl;

  factory Actor.fromJson(Map<String, dynamic> jsonSerialization) {
    return Actor(
      id: jsonSerialization['id'] as int?,
      actorId: jsonSerialization['actorId'] as String,
      pubkey: jsonSerialization['pubkey'] as String,
      role: jsonSerialization['role'] as String,
      status: jsonSerialization['status'] as String?,
      registeredAt: jsonSerialization['registeredAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['registeredAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String actorId;

  String pubkey;

  String role;

  String status;

  DateTime registeredAt;

  /// Returns a shallow copy of this [Actor]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Actor copyWith({
    int? id,
    String? actorId,
    String? pubkey,
    String? role,
    String? status,
    DateTime? registeredAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Actor',
      if (id != null) 'id': id,
      'actorId': actorId,
      'pubkey': pubkey,
      'role': role,
      'status': status,
      'registeredAt': registeredAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Actor',
      if (id != null) 'id': id,
      'actorId': actorId,
      'pubkey': pubkey,
      'role': role,
      'status': status,
      'registeredAt': registeredAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ActorImpl extends Actor {
  _ActorImpl({
    int? id,
    required String actorId,
    required String pubkey,
    required String role,
    String? status,
    DateTime? registeredAt,
  }) : super._(
         id: id,
         actorId: actorId,
         pubkey: pubkey,
         role: role,
         status: status,
         registeredAt: registeredAt,
       );

  /// Returns a shallow copy of this [Actor]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Actor copyWith({
    Object? id = _Undefined,
    String? actorId,
    String? pubkey,
    String? role,
    String? status,
    DateTime? registeredAt,
  }) {
    return Actor(
      id: id is int? ? id : this.id,
      actorId: actorId ?? this.actorId,
      pubkey: pubkey ?? this.pubkey,
      role: role ?? this.role,
      status: status ?? this.status,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }
}
