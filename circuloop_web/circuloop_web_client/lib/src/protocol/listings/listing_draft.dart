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

abstract class ListingDraft
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ListingDraft._({
    this.listingId,
    this.lotId,
    required this.material,
    required this.condition,
    required this.weightKg,
    this.note,
    this.lat,
    this.lon,
    this.ownerId,
    this.actorName,
    this.ts,
  });

  factory ListingDraft({
    String? listingId,
    String? lotId,
    required String material,
    required String condition,
    required int weightKg,
    String? note,
    String? lat,
    String? lon,
    String? ownerId,
    String? actorName,
    int? ts,
  }) = _ListingDraftImpl;

  factory ListingDraft.fromJson(Map<String, dynamic> jsonSerialization) {
    return ListingDraft(
      listingId: jsonSerialization['listingId'] as String?,
      lotId: jsonSerialization['lotId'] as String?,
      material: jsonSerialization['material'] as String,
      condition: jsonSerialization['condition'] as String,
      weightKg: jsonSerialization['weightKg'] as int,
      note: jsonSerialization['note'] as String?,
      lat: jsonSerialization['lat'] as String?,
      lon: jsonSerialization['lon'] as String?,
      ownerId: jsonSerialization['ownerId'] as String?,
      actorName: jsonSerialization['actorName'] as String?,
      ts: jsonSerialization['ts'] as int?,
    );
  }

  String? listingId;

  String? lotId;

  String material;

  String condition;

  int weightKg;

  String? note;

  String? lat;

  String? lon;

  String? ownerId;

  String? actorName;

  int? ts;

  /// Returns a shallow copy of this [ListingDraft]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ListingDraft copyWith({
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
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ListingDraft',
      if (listingId != null) 'listingId': listingId,
      if (lotId != null) 'lotId': lotId,
      'material': material,
      'condition': condition,
      'weightKg': weightKg,
      if (note != null) 'note': note,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (ownerId != null) 'ownerId': ownerId,
      if (actorName != null) 'actorName': actorName,
      if (ts != null) 'ts': ts,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ListingDraft',
      if (listingId != null) 'listingId': listingId,
      if (lotId != null) 'lotId': lotId,
      'material': material,
      'condition': condition,
      'weightKg': weightKg,
      if (note != null) 'note': note,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (ownerId != null) 'ownerId': ownerId,
      if (actorName != null) 'actorName': actorName,
      if (ts != null) 'ts': ts,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ListingDraftImpl extends ListingDraft {
  _ListingDraftImpl({
    String? listingId,
    String? lotId,
    required String material,
    required String condition,
    required int weightKg,
    String? note,
    String? lat,
    String? lon,
    String? ownerId,
    String? actorName,
    int? ts,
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
       );

  /// Returns a shallow copy of this [ListingDraft]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ListingDraft copyWith({
    Object? listingId = _Undefined,
    Object? lotId = _Undefined,
    String? material,
    String? condition,
    int? weightKg,
    Object? note = _Undefined,
    Object? lat = _Undefined,
    Object? lon = _Undefined,
    Object? ownerId = _Undefined,
    Object? actorName = _Undefined,
    Object? ts = _Undefined,
  }) {
    return ListingDraft(
      listingId: listingId is String? ? listingId : this.listingId,
      lotId: lotId is String? ? lotId : this.lotId,
      material: material ?? this.material,
      condition: condition ?? this.condition,
      weightKg: weightKg ?? this.weightKg,
      note: note is String? ? note : this.note,
      lat: lat is String? ? lat : this.lat,
      lon: lon is String? ? lon : this.lon,
      ownerId: ownerId is String? ? ownerId : this.ownerId,
      actorName: actorName is String? ? actorName : this.actorName,
      ts: ts is int? ? ts : this.ts,
    );
  }
}
