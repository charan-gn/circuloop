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
import 'package:circuloop_web_client/src/protocol/protocol.dart' as _iaw9mwz7;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../listings/listing_draft.dart' as _ifkf41fu;
import '../mesh/mesh_chat_draft.dart' as _ixb6g56b;

abstract class MeshRelayRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MeshRelayRequest._({
    required this.listings,
    required this.chats,
  });

  factory MeshRelayRequest({
    required List<_ifkf41fu.ListingDraft> listings,
    required List<_ixb6g56b.MeshChatDraft> chats,
  }) = _MeshRelayRequestImpl;

  factory MeshRelayRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return MeshRelayRequest(
      listings: _iaw9mwz7.Protocol().deserialize<List<_ifkf41fu.ListingDraft>>(
        jsonSerialization['listings'],
      ),
      chats: _iaw9mwz7.Protocol().deserialize<List<_ixb6g56b.MeshChatDraft>>(
        jsonSerialization['chats'],
      ),
    );
  }

  List<_ifkf41fu.ListingDraft> listings;

  List<_ixb6g56b.MeshChatDraft> chats;

  /// Returns a shallow copy of this [MeshRelayRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MeshRelayRequest copyWith({
    List<_ifkf41fu.ListingDraft>? listings,
    List<_ixb6g56b.MeshChatDraft>? chats,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MeshRelayRequest',
      'listings': listings.toJson(valueToJson: (v) => v.toJson()),
      'chats': chats.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MeshRelayRequest',
      'listings': listings.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'chats': chats.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _MeshRelayRequestImpl extends MeshRelayRequest {
  _MeshRelayRequestImpl({
    required List<_ifkf41fu.ListingDraft> listings,
    required List<_ixb6g56b.MeshChatDraft> chats,
  }) : super._(
         listings: listings,
         chats: chats,
       );

  /// Returns a shallow copy of this [MeshRelayRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MeshRelayRequest copyWith({
    List<_ifkf41fu.ListingDraft>? listings,
    List<_ixb6g56b.MeshChatDraft>? chats,
  }) {
    return MeshRelayRequest(
      listings: listings ?? this.listings.map((e0) => e0.copyWith()).toList(),
      chats: chats ?? this.chats.map((e0) => e0.copyWith()).toList(),
    );
  }
}
