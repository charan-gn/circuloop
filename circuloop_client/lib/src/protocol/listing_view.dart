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
    required this.ownerActorId,
    required this.materialCode,
    required this.material,
    required this.grade,
    required this.quantityGrams,
    required this.soldGrams,
    required this.reservedGrams,
    required this.availableGrams,
    required this.pricePerKgPaise,
    required this.expiresAt,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ListingView({
    required String listingId,
    required String lotId,
    required String ownerActorId,
    required int materialCode,
    required String material,
    required int grade,
    required int quantityGrams,
    required int soldGrams,
    required int reservedGrams,
    required int availableGrams,
    required int pricePerKgPaise,
    required int expiresAt,
    required String status,
    required int createdAt,
    required int updatedAt,
  }) = _ListingViewImpl;

  factory ListingView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ListingView(
      listingId: jsonSerialization['listingId'] as String,
      lotId: jsonSerialization['lotId'] as String,
      ownerActorId: jsonSerialization['ownerActorId'] as String,
      materialCode: jsonSerialization['materialCode'] as int,
      material: jsonSerialization['material'] as String,
      grade: jsonSerialization['grade'] as int,
      quantityGrams: jsonSerialization['quantityGrams'] as int,
      soldGrams: jsonSerialization['soldGrams'] as int,
      reservedGrams: jsonSerialization['reservedGrams'] as int,
      availableGrams: jsonSerialization['availableGrams'] as int,
      pricePerKgPaise: jsonSerialization['pricePerKgPaise'] as int,
      expiresAt: jsonSerialization['expiresAt'] as int,
      status: jsonSerialization['status'] as String,
      createdAt: jsonSerialization['createdAt'] as int,
      updatedAt: jsonSerialization['updatedAt'] as int,
    );
  }

  String listingId;

  String lotId;

  String ownerActorId;

  int materialCode;

  String material;

  int grade;

  int quantityGrams;

  int soldGrams;

  int reservedGrams;

  int availableGrams;

  int pricePerKgPaise;

  int expiresAt;

  String status;

  int createdAt;

  int updatedAt;

  /// Returns a shallow copy of this [ListingView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ListingView copyWith({
    String? listingId,
    String? lotId,
    String? ownerActorId,
    int? materialCode,
    String? material,
    int? grade,
    int? quantityGrams,
    int? soldGrams,
    int? reservedGrams,
    int? availableGrams,
    int? pricePerKgPaise,
    int? expiresAt,
    String? status,
    int? createdAt,
    int? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ListingView',
      'listingId': listingId,
      'lotId': lotId,
      'ownerActorId': ownerActorId,
      'materialCode': materialCode,
      'material': material,
      'grade': grade,
      'quantityGrams': quantityGrams,
      'soldGrams': soldGrams,
      'reservedGrams': reservedGrams,
      'availableGrams': availableGrams,
      'pricePerKgPaise': pricePerKgPaise,
      'expiresAt': expiresAt,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ListingView',
      'listingId': listingId,
      'lotId': lotId,
      'ownerActorId': ownerActorId,
      'materialCode': materialCode,
      'material': material,
      'grade': grade,
      'quantityGrams': quantityGrams,
      'soldGrams': soldGrams,
      'reservedGrams': reservedGrams,
      'availableGrams': availableGrams,
      'pricePerKgPaise': pricePerKgPaise,
      'expiresAt': expiresAt,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ListingViewImpl extends ListingView {
  _ListingViewImpl({
    required String listingId,
    required String lotId,
    required String ownerActorId,
    required int materialCode,
    required String material,
    required int grade,
    required int quantityGrams,
    required int soldGrams,
    required int reservedGrams,
    required int availableGrams,
    required int pricePerKgPaise,
    required int expiresAt,
    required String status,
    required int createdAt,
    required int updatedAt,
  }) : super._(
         listingId: listingId,
         lotId: lotId,
         ownerActorId: ownerActorId,
         materialCode: materialCode,
         material: material,
         grade: grade,
         quantityGrams: quantityGrams,
         soldGrams: soldGrams,
         reservedGrams: reservedGrams,
         availableGrams: availableGrams,
         pricePerKgPaise: pricePerKgPaise,
         expiresAt: expiresAt,
         status: status,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [ListingView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ListingView copyWith({
    String? listingId,
    String? lotId,
    String? ownerActorId,
    int? materialCode,
    String? material,
    int? grade,
    int? quantityGrams,
    int? soldGrams,
    int? reservedGrams,
    int? availableGrams,
    int? pricePerKgPaise,
    int? expiresAt,
    String? status,
    int? createdAt,
    int? updatedAt,
  }) {
    return ListingView(
      listingId: listingId ?? this.listingId,
      lotId: lotId ?? this.lotId,
      ownerActorId: ownerActorId ?? this.ownerActorId,
      materialCode: materialCode ?? this.materialCode,
      material: material ?? this.material,
      grade: grade ?? this.grade,
      quantityGrams: quantityGrams ?? this.quantityGrams,
      soldGrams: soldGrams ?? this.soldGrams,
      reservedGrams: reservedGrams ?? this.reservedGrams,
      availableGrams: availableGrams ?? this.availableGrams,
      pricePerKgPaise: pricePerKgPaise ?? this.pricePerKgPaise,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
