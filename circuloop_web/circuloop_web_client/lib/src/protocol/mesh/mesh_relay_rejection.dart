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

abstract class MeshRelayRejection
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MeshRelayRejection._({
    this.id,
    required this.kind,
    required this.error,
    required this.detail,
  });

  factory MeshRelayRejection({
    String? id,
    required String kind,
    required String error,
    required String detail,
  }) = _MeshRelayRejectionImpl;

  factory MeshRelayRejection.fromJson(Map<String, dynamic> jsonSerialization) {
    return MeshRelayRejection(
      id: jsonSerialization['id'] as String?,
      kind: jsonSerialization['kind'] as String,
      error: jsonSerialization['error'] as String,
      detail: jsonSerialization['detail'] as String,
    );
  }

  String? id;

  String kind;

  String error;

  String detail;

  /// Returns a shallow copy of this [MeshRelayRejection]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MeshRelayRejection copyWith({
    String? id,
    String? kind,
    String? error,
    String? detail,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MeshRelayRejection',
      if (id != null) 'id': id,
      'kind': kind,
      'error': error,
      'detail': detail,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MeshRelayRejection',
      if (id != null) 'id': id,
      'kind': kind,
      'error': error,
      'detail': detail,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MeshRelayRejectionImpl extends MeshRelayRejection {
  _MeshRelayRejectionImpl({
    String? id,
    required String kind,
    required String error,
    required String detail,
  }) : super._(
         id: id,
         kind: kind,
         error: error,
         detail: detail,
       );

  /// Returns a shallow copy of this [MeshRelayRejection]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MeshRelayRejection copyWith({
    Object? id = _Undefined,
    String? kind,
    String? error,
    String? detail,
  }) {
    return MeshRelayRejection(
      id: id is String? ? id : this.id,
      kind: kind ?? this.kind,
      error: error ?? this.error,
      detail: detail ?? this.detail,
    );
  }
}
