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

abstract class ActorView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ActorView._({
    required this.actorId,
    required this.publicKeyHex,
    required this.displayName,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  factory ActorView({
    required String actorId,
    required String publicKeyHex,
    required String displayName,
    required String role,
    required String status,
    required int createdAt,
  }) = _ActorViewImpl;

  factory ActorView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ActorView(
      actorId: jsonSerialization['actorId'] as String,
      publicKeyHex: jsonSerialization['publicKeyHex'] as String,
      displayName: jsonSerialization['displayName'] as String,
      role: jsonSerialization['role'] as String,
      status: jsonSerialization['status'] as String,
      createdAt: jsonSerialization['createdAt'] as int,
    );
  }

  String actorId;

  String publicKeyHex;

  String displayName;

  String role;

  String status;

  int createdAt;

  /// Returns a shallow copy of this [ActorView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ActorView copyWith({
    String? actorId,
    String? publicKeyHex,
    String? displayName,
    String? role,
    String? status,
    int? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ActorView',
      'actorId': actorId,
      'publicKeyHex': publicKeyHex,
      'displayName': displayName,
      'role': role,
      'status': status,
      'createdAt': createdAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ActorView',
      'actorId': actorId,
      'publicKeyHex': publicKeyHex,
      'displayName': displayName,
      'role': role,
      'status': status,
      'createdAt': createdAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ActorViewImpl extends ActorView {
  _ActorViewImpl({
    required String actorId,
    required String publicKeyHex,
    required String displayName,
    required String role,
    required String status,
    required int createdAt,
  }) : super._(
         actorId: actorId,
         publicKeyHex: publicKeyHex,
         displayName: displayName,
         role: role,
         status: status,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ActorView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ActorView copyWith({
    String? actorId,
    String? publicKeyHex,
    String? displayName,
    String? role,
    String? status,
    int? createdAt,
  }) {
    return ActorView(
      actorId: actorId ?? this.actorId,
      publicKeyHex: publicKeyHex ?? this.publicKeyHex,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
