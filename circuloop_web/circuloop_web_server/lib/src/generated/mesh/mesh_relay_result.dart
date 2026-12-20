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
import 'package:circuloop_web_server/src/generated/protocol.dart' as _ipemn83y;
import 'package:serverpod/serverpod.dart' as _is;
import '../mesh/mesh_relay_rejection.dart' as _ivzyi8qw;

abstract class MeshRelayResult
    implements _is.SerializableModel, _is.ProtocolSerialization {
  MeshRelayResult._({
    required this.accepted,
    required this.acceptedListings,
    required this.acceptedChats,
    required this.rejected,
    required this.updatedAt,
  });

  factory MeshRelayResult({
    required List<String> accepted,
    required List<String> acceptedListings,
    required List<String> acceptedChats,
    required List<_ivzyi8qw.MeshRelayRejection> rejected,
    required int updatedAt,
  }) = _MeshRelayResultImpl;

  factory MeshRelayResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return MeshRelayResult(
      accepted: _ipemn83y.Protocol().deserialize<List<String>>(
        jsonSerialization['accepted'],
      ),
      acceptedListings: _ipemn83y.Protocol().deserialize<List<String>>(
        jsonSerialization['acceptedListings'],
      ),
      acceptedChats: _ipemn83y.Protocol().deserialize<List<String>>(
        jsonSerialization['acceptedChats'],
      ),
      rejected: _ipemn83y.Protocol()
          .deserialize<List<_ivzyi8qw.MeshRelayRejection>>(
            jsonSerialization['rejected'],
          ),
      updatedAt: jsonSerialization['updatedAt'] as int,
    );
  }

  List<String> accepted;

  List<String> acceptedListings;

  List<String> acceptedChats;

  List<_ivzyi8qw.MeshRelayRejection> rejected;

  int updatedAt;

  /// Returns a shallow copy of this [MeshRelayResult]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MeshRelayResult copyWith({
    List<String>? accepted,
    List<String>? acceptedListings,
    List<String>? acceptedChats,
    List<_ivzyi8qw.MeshRelayRejection>? rejected,
    int? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MeshRelayResult',
      'accepted': accepted.toJson(),
      'acceptedListings': acceptedListings.toJson(),
      'acceptedChats': acceptedChats.toJson(),
      'rejected': rejected.toJson(valueToJson: (v) => v.toJson()),
      'updatedAt': updatedAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MeshRelayResult',
      'accepted': accepted.toJson(),
      'acceptedListings': acceptedListings.toJson(),
      'acceptedChats': acceptedChats.toJson(),
      'rejected': rejected.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'updatedAt': updatedAt,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _MeshRelayResultImpl extends MeshRelayResult {
  _MeshRelayResultImpl({
    required List<String> accepted,
    required List<String> acceptedListings,
    required List<String> acceptedChats,
    required List<_ivzyi8qw.MeshRelayRejection> rejected,
    required int updatedAt,
  }) : super._(
         accepted: accepted,
         acceptedListings: acceptedListings,
         acceptedChats: acceptedChats,
         rejected: rejected,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [MeshRelayResult]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MeshRelayResult copyWith({
    List<String>? accepted,
    List<String>? acceptedListings,
    List<String>? acceptedChats,
    List<_ivzyi8qw.MeshRelayRejection>? rejected,
    int? updatedAt,
  }) {
    return MeshRelayResult(
      accepted: accepted ?? this.accepted.map((e0) => e0).toList(),
      acceptedListings:
          acceptedListings ?? this.acceptedListings.map((e0) => e0).toList(),
      acceptedChats:
          acceptedChats ?? this.acceptedChats.map((e0) => e0).toList(),
      rejected: rejected ?? this.rejected.map((e0) => e0.copyWith()).toList(),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
