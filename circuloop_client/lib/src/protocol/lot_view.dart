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

abstract class LotView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LotView._({
    required this.lotId,
    required this.ownerActorId,
    required this.materialCode,
    required this.material,
    required this.grade,
    required this.contaminationBps,
    required this.grams,
    required this.heldGrams,
    required this.reservedGrams,
    required this.inTransitGrams,
    required this.availableGrams,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LotView({
    required String lotId,
    required String ownerActorId,
    required int materialCode,
    required String material,
    required int grade,
    required int contaminationBps,
    required int grams,
    required int heldGrams,
    required int reservedGrams,
    required int inTransitGrams,
    required int availableGrams,
    required String status,
    required int createdAt,
    required int updatedAt,
  }) = _LotViewImpl;

  factory LotView.fromJson(Map<String, dynamic> jsonSerialization) {
    return LotView(
      lotId: jsonSerialization['lotId'] as String,
      ownerActorId: jsonSerialization['ownerActorId'] as String,
      materialCode: jsonSerialization['materialCode'] as int,
      material: jsonSerialization['material'] as String,
      grade: jsonSerialization['grade'] as int,
      contaminationBps: jsonSerialization['contaminationBps'] as int,
      grams: jsonSerialization['grams'] as int,
      heldGrams: jsonSerialization['heldGrams'] as int,
      reservedGrams: jsonSerialization['reservedGrams'] as int,
      inTransitGrams: jsonSerialization['inTransitGrams'] as int,
      availableGrams: jsonSerialization['availableGrams'] as int,
      status: jsonSerialization['status'] as String,
      createdAt: jsonSerialization['createdAt'] as int,
      updatedAt: jsonSerialization['updatedAt'] as int,
    );
  }

  String lotId;

  String ownerActorId;

  int materialCode;

  String material;

  int grade;

  int contaminationBps;

  int grams;

  int heldGrams;

  int reservedGrams;

  int inTransitGrams;

  int availableGrams;

  String status;

  int createdAt;

  int updatedAt;

  /// Returns a shallow copy of this [LotView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LotView copyWith({
    String? lotId,
    String? ownerActorId,
    int? materialCode,
    String? material,
    int? grade,
    int? contaminationBps,
    int? grams,
    int? heldGrams,
    int? reservedGrams,
    int? inTransitGrams,
    int? availableGrams,
    String? status,
    int? createdAt,
    int? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LotView',
      'lotId': lotId,
      'ownerActorId': ownerActorId,
      'materialCode': materialCode,
      'material': material,
      'grade': grade,
      'contaminationBps': contaminationBps,
      'grams': grams,
      'heldGrams': heldGrams,
      'reservedGrams': reservedGrams,
      'inTransitGrams': inTransitGrams,
      'availableGrams': availableGrams,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LotView',
      'lotId': lotId,
      'ownerActorId': ownerActorId,
      'materialCode': materialCode,
      'material': material,
      'grade': grade,
      'contaminationBps': contaminationBps,
      'grams': grams,
      'heldGrams': heldGrams,
      'reservedGrams': reservedGrams,
      'inTransitGrams': inTransitGrams,
      'availableGrams': availableGrams,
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

class _LotViewImpl extends LotView {
  _LotViewImpl({
    required String lotId,
    required String ownerActorId,
    required int materialCode,
    required String material,
    required int grade,
    required int contaminationBps,
    required int grams,
    required int heldGrams,
    required int reservedGrams,
    required int inTransitGrams,
    required int availableGrams,
    required String status,
    required int createdAt,
    required int updatedAt,
  }) : super._(
         lotId: lotId,
         ownerActorId: ownerActorId,
         materialCode: materialCode,
         material: material,
         grade: grade,
         contaminationBps: contaminationBps,
         grams: grams,
         heldGrams: heldGrams,
         reservedGrams: reservedGrams,
         inTransitGrams: inTransitGrams,
         availableGrams: availableGrams,
         status: status,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [LotView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LotView copyWith({
    String? lotId,
    String? ownerActorId,
    int? materialCode,
    String? material,
    int? grade,
    int? contaminationBps,
    int? grams,
    int? heldGrams,
    int? reservedGrams,
    int? inTransitGrams,
    int? availableGrams,
    String? status,
    int? createdAt,
    int? updatedAt,
  }) {
    return LotView(
      lotId: lotId ?? this.lotId,
      ownerActorId: ownerActorId ?? this.ownerActorId,
      materialCode: materialCode ?? this.materialCode,
      material: material ?? this.material,
      grade: grade ?? this.grade,
      contaminationBps: contaminationBps ?? this.contaminationBps,
      grams: grams ?? this.grams,
      heldGrams: heldGrams ?? this.heldGrams,
      reservedGrams: reservedGrams ?? this.reservedGrams,
      inTransitGrams: inTransitGrams ?? this.inTransitGrams,
      availableGrams: availableGrams ?? this.availableGrams,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
