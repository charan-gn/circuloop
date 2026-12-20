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

abstract class CollectionWeather
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CollectionWeather._({
    required this.temperatureC,
    required this.precipitationMm,
    required this.windKph,
    required this.observedAt,
    required this.source,
    required this.isDummy,
  });

  factory CollectionWeather({
    required double temperatureC,
    required double precipitationMm,
    required double windKph,
    required String observedAt,
    required String source,
    required bool isDummy,
  }) = _CollectionWeatherImpl;

  factory CollectionWeather.fromJson(Map<String, dynamic> jsonSerialization) {
    return CollectionWeather(
      temperatureC: (jsonSerialization['temperatureC'] as num).toDouble(),
      precipitationMm: (jsonSerialization['precipitationMm'] as num).toDouble(),
      windKph: (jsonSerialization['windKph'] as num).toDouble(),
      observedAt: jsonSerialization['observedAt'] as String,
      source: jsonSerialization['source'] as String,
      isDummy: _isc.BoolJsonExtension.fromJson(jsonSerialization['isDummy']),
    );
  }

  double temperatureC;

  double precipitationMm;

  double windKph;

  String observedAt;

  String source;

  bool isDummy;

  /// Returns a shallow copy of this [CollectionWeather]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CollectionWeather copyWith({
    double? temperatureC,
    double? precipitationMm,
    double? windKph,
    String? observedAt,
    String? source,
    bool? isDummy,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CollectionWeather',
      'temperatureC': temperatureC,
      'precipitationMm': precipitationMm,
      'windKph': windKph,
      'observedAt': observedAt,
      'source': source,
      'isDummy': isDummy,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CollectionWeather',
      'temperatureC': temperatureC,
      'precipitationMm': precipitationMm,
      'windKph': windKph,
      'observedAt': observedAt,
      'source': source,
      'isDummy': isDummy,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CollectionWeatherImpl extends CollectionWeather {
  _CollectionWeatherImpl({
    required double temperatureC,
    required double precipitationMm,
    required double windKph,
    required String observedAt,
    required String source,
    required bool isDummy,
  }) : super._(
         temperatureC: temperatureC,
         precipitationMm: precipitationMm,
         windKph: windKph,
         observedAt: observedAt,
         source: source,
         isDummy: isDummy,
       );

  /// Returns a shallow copy of this [CollectionWeather]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CollectionWeather copyWith({
    double? temperatureC,
    double? precipitationMm,
    double? windKph,
    String? observedAt,
    String? source,
    bool? isDummy,
  }) {
    return CollectionWeather(
      temperatureC: temperatureC ?? this.temperatureC,
      precipitationMm: precipitationMm ?? this.precipitationMm,
      windKph: windKph ?? this.windKph,
      observedAt: observedAt ?? this.observedAt,
      source: source ?? this.source,
      isDummy: isDummy ?? this.isDummy,
    );
  }
}
