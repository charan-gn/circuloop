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

abstract class Lot
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Lot._({
    this.id,
    required this.lotId,
    required this.material,
    required this.condition,
    required this.grade,
    required this.contaminationBps,
    required this.weightG,
    required this.ownerId,
    required this.status,
    this.pendingReceiverId,
    this.pendingSenderId,
    required this.originMsgId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Lot({
    int? id,
    required String lotId,
    required int material,
    required int condition,
    required int grade,
    required int contaminationBps,
    required int weightG,
    required String ownerId,
    required String status,
    String? pendingReceiverId,
    String? pendingSenderId,
    required String originMsgId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _LotImpl;

  factory Lot.fromJson(Map<String, dynamic> jsonSerialization) {
    return Lot(
      id: jsonSerialization['id'] as int?,
      lotId: jsonSerialization['lotId'] as String,
      material: jsonSerialization['material'] as int,
      condition: jsonSerialization['condition'] as int,
      grade: jsonSerialization['grade'] as int,
      contaminationBps: jsonSerialization['contaminationBps'] as int,
      weightG: jsonSerialization['weightG'] as int,
      ownerId: jsonSerialization['ownerId'] as String,
      status: jsonSerialization['status'] as String,
      pendingReceiverId: jsonSerialization['pendingReceiverId'] as String?,
      pendingSenderId: jsonSerialization['pendingSenderId'] as String?,
      originMsgId: jsonSerialization['originMsgId'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String lotId;

  int material;

  int condition;

  int grade;

  int contaminationBps;

  int weightG;

  String ownerId;

  String status;

  String? pendingReceiverId;

  String? pendingSenderId;

  String originMsgId;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [Lot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Lot copyWith({
    int? id,
    String? lotId,
    int? material,
    int? condition,
    int? grade,
    int? contaminationBps,
    int? weightG,
    String? ownerId,
    String? status,
    String? pendingReceiverId,
    String? pendingSenderId,
    String? originMsgId,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Lot',
      if (id != null) 'id': id,
      'lotId': lotId,
      'material': material,
      'condition': condition,
      'grade': grade,
      'contaminationBps': contaminationBps,
      'weightG': weightG,
      'ownerId': ownerId,
      'status': status,
      if (pendingReceiverId != null) 'pendingReceiverId': pendingReceiverId,
      if (pendingSenderId != null) 'pendingSenderId': pendingSenderId,
      'originMsgId': originMsgId,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Lot',
      if (id != null) 'id': id,
      'lotId': lotId,
      'material': material,
      'condition': condition,
      'grade': grade,
      'contaminationBps': contaminationBps,
      'weightG': weightG,
      'ownerId': ownerId,
      'status': status,
      if (pendingReceiverId != null) 'pendingReceiverId': pendingReceiverId,
      if (pendingSenderId != null) 'pendingSenderId': pendingSenderId,
      'originMsgId': originMsgId,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LotImpl extends Lot {
  _LotImpl({
    int? id,
    required String lotId,
    required int material,
    required int condition,
    required int grade,
    required int contaminationBps,
    required int weightG,
    required String ownerId,
    required String status,
    String? pendingReceiverId,
    String? pendingSenderId,
    required String originMsgId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         lotId: lotId,
         material: material,
         condition: condition,
         grade: grade,
         contaminationBps: contaminationBps,
         weightG: weightG,
         ownerId: ownerId,
         status: status,
         pendingReceiverId: pendingReceiverId,
         pendingSenderId: pendingSenderId,
         originMsgId: originMsgId,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Lot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Lot copyWith({
    Object? id = _Undefined,
    String? lotId,
    int? material,
    int? condition,
    int? grade,
    int? contaminationBps,
    int? weightG,
    String? ownerId,
    String? status,
    Object? pendingReceiverId = _Undefined,
    Object? pendingSenderId = _Undefined,
    String? originMsgId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Lot(
      id: id is int? ? id : this.id,
      lotId: lotId ?? this.lotId,
      material: material ?? this.material,
      condition: condition ?? this.condition,
      grade: grade ?? this.grade,
      contaminationBps: contaminationBps ?? this.contaminationBps,
      weightG: weightG ?? this.weightG,
      ownerId: ownerId ?? this.ownerId,
      status: status ?? this.status,
      pendingReceiverId: pendingReceiverId is String?
          ? pendingReceiverId
          : this.pendingReceiverId,
      pendingSenderId: pendingSenderId is String?
          ? pendingSenderId
          : this.pendingSenderId,
      originMsgId: originMsgId ?? this.originMsgId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
