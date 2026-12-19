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

abstract class PriceTableView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PriceTableView._({
    required this.materialCode,
    required this.material,
    required this.medianPricePerKgPaise,
    required this.sampleCount,
    required this.windowSize,
    required this.updatedAt,
  });

  factory PriceTableView({
    required int materialCode,
    required String material,
    required int medianPricePerKgPaise,
    required int sampleCount,
    required int windowSize,
    required int updatedAt,
  }) = _PriceTableViewImpl;

  factory PriceTableView.fromJson(Map<String, dynamic> jsonSerialization) {
    return PriceTableView(
      materialCode: jsonSerialization['materialCode'] as int,
      material: jsonSerialization['material'] as String,
      medianPricePerKgPaise: jsonSerialization['medianPricePerKgPaise'] as int,
      sampleCount: jsonSerialization['sampleCount'] as int,
      windowSize: jsonSerialization['windowSize'] as int,
      updatedAt: jsonSerialization['updatedAt'] as int,
    );
  }

  int materialCode;

  String material;

  int medianPricePerKgPaise;

  int sampleCount;

  int windowSize;

  int updatedAt;

  /// Returns a shallow copy of this [PriceTableView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PriceTableView copyWith({
    int? materialCode,
    String? material,
    int? medianPricePerKgPaise,
    int? sampleCount,
    int? windowSize,
    int? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PriceTableView',
      'materialCode': materialCode,
      'material': material,
      'medianPricePerKgPaise': medianPricePerKgPaise,
      'sampleCount': sampleCount,
      'windowSize': windowSize,
      'updatedAt': updatedAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PriceTableView',
      'materialCode': materialCode,
      'material': material,
      'medianPricePerKgPaise': medianPricePerKgPaise,
      'sampleCount': sampleCount,
      'windowSize': windowSize,
      'updatedAt': updatedAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PriceTableViewImpl extends PriceTableView {
  _PriceTableViewImpl({
    required int materialCode,
    required String material,
    required int medianPricePerKgPaise,
    required int sampleCount,
    required int windowSize,
    required int updatedAt,
  }) : super._(
         materialCode: materialCode,
         material: material,
         medianPricePerKgPaise: medianPricePerKgPaise,
         sampleCount: sampleCount,
         windowSize: windowSize,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [PriceTableView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PriceTableView copyWith({
    int? materialCode,
    String? material,
    int? medianPricePerKgPaise,
    int? sampleCount,
    int? windowSize,
    int? updatedAt,
  }) {
    return PriceTableView(
      materialCode: materialCode ?? this.materialCode,
      material: material ?? this.material,
      medianPricePerKgPaise:
          medianPricePerKgPaise ?? this.medianPricePerKgPaise,
      sampleCount: sampleCount ?? this.sampleCount,
      windowSize: windowSize ?? this.windowSize,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
