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

abstract class CollectionHoliday
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CollectionHoliday._({
    required this.date,
    required this.name,
    required this.localName,
    required this.countryCode,
    required this.source,
    required this.isDummy,
  });

  factory CollectionHoliday({
    required String date,
    required String name,
    required String localName,
    required String countryCode,
    required String source,
    required bool isDummy,
  }) = _CollectionHolidayImpl;

  factory CollectionHoliday.fromJson(Map<String, dynamic> jsonSerialization) {
    return CollectionHoliday(
      date: jsonSerialization['date'] as String,
      name: jsonSerialization['name'] as String,
      localName: jsonSerialization['localName'] as String,
      countryCode: jsonSerialization['countryCode'] as String,
      source: jsonSerialization['source'] as String,
      isDummy: _isc.BoolJsonExtension.fromJson(jsonSerialization['isDummy']),
    );
  }

  String date;

  String name;

  String localName;

  String countryCode;

  String source;

  bool isDummy;

  /// Returns a shallow copy of this [CollectionHoliday]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CollectionHoliday copyWith({
    String? date,
    String? name,
    String? localName,
    String? countryCode,
    String? source,
    bool? isDummy,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CollectionHoliday',
      'date': date,
      'name': name,
      'localName': localName,
      'countryCode': countryCode,
      'source': source,
      'isDummy': isDummy,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CollectionHoliday',
      'date': date,
      'name': name,
      'localName': localName,
      'countryCode': countryCode,
      'source': source,
      'isDummy': isDummy,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CollectionHolidayImpl extends CollectionHoliday {
  _CollectionHolidayImpl({
    required String date,
    required String name,
    required String localName,
    required String countryCode,
    required String source,
    required bool isDummy,
  }) : super._(
         date: date,
         name: name,
         localName: localName,
         countryCode: countryCode,
         source: source,
         isDummy: isDummy,
       );

  /// Returns a shallow copy of this [CollectionHoliday]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CollectionHoliday copyWith({
    String? date,
    String? name,
    String? localName,
    String? countryCode,
    String? source,
    bool? isDummy,
  }) {
    return CollectionHoliday(
      date: date ?? this.date,
      name: name ?? this.name,
      localName: localName ?? this.localName,
      countryCode: countryCode ?? this.countryCode,
      source: source ?? this.source,
      isDummy: isDummy ?? this.isDummy,
    );
  }
}
