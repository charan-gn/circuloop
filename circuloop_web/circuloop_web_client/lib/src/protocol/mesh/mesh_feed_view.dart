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
import '../listings/chat_message_view.dart' as _i7m5hybg;
import '../listings/listing_view.dart' as _itx68yg2;

abstract class MeshFeedView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MeshFeedView._({
    required this.updatedAt,
    required this.serverTime,
    required this.listings,
    required this.chats,
  });

  factory MeshFeedView({
    required int updatedAt,
    required int serverTime,
    required List<_itx68yg2.ListingView> listings,
    required List<_i7m5hybg.ChatMessageView> chats,
  }) = _MeshFeedViewImpl;

  factory MeshFeedView.fromJson(Map<String, dynamic> jsonSerialization) {
    return MeshFeedView(
      updatedAt: jsonSerialization['updatedAt'] as int,
      serverTime: jsonSerialization['serverTime'] as int,
      listings: _iaw9mwz7.Protocol().deserialize<List<_itx68yg2.ListingView>>(
        jsonSerialization['listings'],
      ),
      chats: _iaw9mwz7.Protocol().deserialize<List<_i7m5hybg.ChatMessageView>>(
        jsonSerialization['chats'],
      ),
    );
  }

  int updatedAt;

  int serverTime;

  List<_itx68yg2.ListingView> listings;

  List<_i7m5hybg.ChatMessageView> chats;

  /// Returns a shallow copy of this [MeshFeedView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MeshFeedView copyWith({
    int? updatedAt,
    int? serverTime,
    List<_itx68yg2.ListingView>? listings,
    List<_i7m5hybg.ChatMessageView>? chats,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MeshFeedView',
      'updatedAt': updatedAt,
      'serverTime': serverTime,
      'listings': listings.toJson(valueToJson: (v) => v.toJson()),
      'chats': chats.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MeshFeedView',
      'updatedAt': updatedAt,
      'serverTime': serverTime,
      'listings': listings.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'chats': chats.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _MeshFeedViewImpl extends MeshFeedView {
  _MeshFeedViewImpl({
    required int updatedAt,
    required int serverTime,
    required List<_itx68yg2.ListingView> listings,
    required List<_i7m5hybg.ChatMessageView> chats,
  }) : super._(
         updatedAt: updatedAt,
         serverTime: serverTime,
         listings: listings,
         chats: chats,
       );

  /// Returns a shallow copy of this [MeshFeedView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MeshFeedView copyWith({
    int? updatedAt,
    int? serverTime,
    List<_itx68yg2.ListingView>? listings,
    List<_i7m5hybg.ChatMessageView>? chats,
  }) {
    return MeshFeedView(
      updatedAt: updatedAt ?? this.updatedAt,
      serverTime: serverTime ?? this.serverTime,
      listings: listings ?? this.listings.map((e0) => e0.copyWith()).toList(),
      chats: chats ?? this.chats.map((e0) => e0.copyWith()).toList(),
    );
  }
}
