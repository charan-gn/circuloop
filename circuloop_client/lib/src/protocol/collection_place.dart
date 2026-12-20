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

abstract class CollectionPlace
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CollectionPlace._({
    required this.name,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.source,
    required this.isDummy,
  });

  factory CollectionPlace({
    required String name,
    required String countryCode,
    required double latitude,
    required double longitude,
    required String source,
    required bool isDummy,
  }) = _CollectionPlaceImpl;

  factory CollectionPlace.fromJson(Map<String, dynamic> jsonSerialization) {
    return CollectionPlace(
      name: jsonSerialization['name'] as String,
      countryCode: jsonSerialization['countryCode'] as String,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      source: jsonSerialization['source'] as String,
      isDummy: _isc.BoolJsonExtension.fromJson(jsonSerialization['isDummy']),
    );
  }

  String name;

  String countryCode;

  double latitude;

  double longitude;

  String source;

  bool isDummy;

  /// Returns a shallow copy of this [CollectionPlace]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CollectionPlace copyWith({
    String? name,
    String? countryCode,
    double? latitude,
    double? longitude,
    String? source,
    bool? isDummy,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CollectionPlace',
      'name': name,
      'countryCode': countryCode,
      'latitude': latitude,
      'longitude': longitude,
      'source': source,
      'isDummy': isDummy,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CollectionPlace',
      'name': name,
      'countryCode': countryCode,
      'latitude': latitude,
      'longitude': longitude,
      'source': source,
      'isDummy': isDummy,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CollectionPlaceImpl extends CollectionPlace {
  _CollectionPlaceImpl({
    required String name,
    required String countryCode,
    required double latitude,
    required double longitude,
    required String source,
    required bool isDummy,
  }) : super._(
         name: name,
         countryCode: countryCode,
         latitude: latitude,
         longitude: longitude,
         source: source,
         isDummy: isDummy,
       );

  /// Returns a shallow copy of this [CollectionPlace]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CollectionPlace copyWith({
    String? name,
    String? countryCode,
    double? latitude,
    double? longitude,
    String? source,
    bool? isDummy,
  }) {
    return CollectionPlace(
      name: name ?? this.name,
      countryCode: countryCode ?? this.countryCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      source: source ?? this.source,
      isDummy: isDummy ?? this.isDummy,
    );
  }
}
