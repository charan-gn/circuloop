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

abstract class ListingView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ListingView._({
    required this.listingId,
    required this.lotId,
    required this.material,
    required this.condition,
    required this.weightKg,
    this.note,
    this.lat,
    this.lon,
    this.ownerId,
    this.actorName,
    required this.ts,
    required this.createdAt,
    required this.updatedAt,
    required this.messageCount,
    this.lastMessageAt,
  });

  factory ListingView({
    required String listingId,
    required String lotId,
    required String material,
    required String condition,
    required int weightKg,
    String? note,
    String? lat,
    String? lon,
    String? ownerId,
    String? actorName,
    required int ts,
    required int createdAt,
    required int updatedAt,
    required int messageCount,
    int? lastMessageAt,
  }) = _ListingViewImpl;

  factory ListingView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ListingView(
      listingId: jsonSerialization['listingId'] as String,
      lotId: jsonSerialization['lotId'] as String,
      material: jsonSerialization['material'] as String,
      condition: jsonSerialization['condition'] as String,
      weightKg: jsonSerialization['weightKg'] as int,
      note: jsonSerialization['note'] as String?,
      lat: jsonSerialization['lat'] as String?,
      lon: jsonSerialization['lon'] as String?,
      ownerId: jsonSerialization['ownerId'] as String?,
      actorName: jsonSerialization['actorName'] as String?,
      ts: jsonSerialization['ts'] as int,
      createdAt: jsonSerialization['createdAt'] as int,
      updatedAt: jsonSerialization['updatedAt'] as int,
      messageCount: jsonSerialization['messageCount'] as int,
      lastMessageAt: jsonSerialization['lastMessageAt'] as int?,
    );
  }

  String listingId;

  String lotId;

  String material;

  String condition;

  int weightKg;

  String? note;

  String? lat;

  String? lon;

  String? ownerId;

  String? actorName;

  int ts;

  int createdAt;

  int updatedAt;

  int messageCount;

  int? lastMessageAt;

  /// Returns a shallow copy of this [ListingView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ListingView copyWith({
    String? listingId,
    String? lotId,
    String? material,
    String? condition,
    int? weightKg,
    String? note,
    String? lat,
    String? lon,
    String? ownerId,
    String? actorName,
    int? ts,
    int? createdAt,
    int? updatedAt,
    int? messageCount,
    int? lastMessageAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ListingView',
      'listingId': listingId,
      'lotId': lotId,
      'material': material,
      'condition': condition,
      'weightKg': weightKg,
      if (note != null) 'note': note,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (ownerId != null) 'ownerId': ownerId,
      if (actorName != null) 'actorName': actorName,
      'ts': ts,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'messageCount': messageCount,
      if (lastMessageAt != null) 'lastMessageAt': lastMessageAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ListingView',
      'listingId': listingId,
      'lotId': lotId,
      'material': material,
      'condition': condition,
      'weightKg': weightKg,
      if (note != null) 'note': note,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (ownerId != null) 'ownerId': ownerId,
      if (actorName != null) 'actorName': actorName,
      'ts': ts,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'messageCount': messageCount,
      if (lastMessageAt != null) 'lastMessageAt': lastMessageAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ListingViewImpl extends ListingView {
  _ListingViewImpl({
    required String listingId,
    required String lotId,
    required String material,
    required String condition,
    required int weightKg,
    String? note,
    String? lat,
    String? lon,
    String? ownerId,
    String? actorName,
    required int ts,
    required int createdAt,
    required int updatedAt,
    required int messageCount,
    int? lastMessageAt,
  }) : super._(
         listingId: listingId,
         lotId: lotId,
         material: material,
         condition: condition,
         weightKg: weightKg,
         note: note,
         lat: lat,
         lon: lon,
         ownerId: ownerId,
         actorName: actorName,
         ts: ts,
         createdAt: createdAt,
         updatedAt: updatedAt,
         messageCount: messageCount,
         lastMessageAt: lastMessageAt,
       );

  /// Returns a shallow copy of this [ListingView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ListingView copyWith({
    String? listingId,
    String? lotId,
    String? material,
    String? condition,
    int? weightKg,
    Object? note = _Undefined,
    Object? lat = _Undefined,
    Object? lon = _Undefined,
    Object? ownerId = _Undefined,
    Object? actorName = _Undefined,
    int? ts,
    int? createdAt,
    int? updatedAt,
    int? messageCount,
    Object? lastMessageAt = _Undefined,
  }) {
    return ListingView(
      listingId: listingId ?? this.listingId,
      lotId: lotId ?? this.lotId,
      material: material ?? this.material,
      condition: condition ?? this.condition,
      weightKg: weightKg ?? this.weightKg,
      note: note is String? ? note : this.note,
      lat: lat is String? ? lat : this.lat,
      lon: lon is String? ? lon : this.lon,
      ownerId: ownerId is String? ? ownerId : this.ownerId,
      actorName: actorName is String? ? actorName : this.actorName,
      ts: ts ?? this.ts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messageCount: messageCount ?? this.messageCount,
      lastMessageAt: lastMessageAt is int? ? lastMessageAt : this.lastMessageAt,
    );
  }
}
