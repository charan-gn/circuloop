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

abstract class SettlementView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SettlementView._({
    required this.settlementId,
    required this.orderId,
    required this.lotId,
    required this.buyerActorId,
    required this.sellerActorId,
    required this.quantityGrams,
    required this.pricePerKgPaise,
    required this.totalPaise,
    required this.sellerPayablePaise,
    required this.buyerRefundPaise,
    required this.status,
    this.buyerLotId,
    this.sellerLotId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SettlementView({
    required String settlementId,
    required String orderId,
    required String lotId,
    required String buyerActorId,
    required String sellerActorId,
    required int quantityGrams,
    required int pricePerKgPaise,
    required int totalPaise,
    required int sellerPayablePaise,
    required int buyerRefundPaise,
    required String status,
    String? buyerLotId,
    String? sellerLotId,
    required int createdAt,
    required int updatedAt,
  }) = _SettlementViewImpl;

  factory SettlementView.fromJson(Map<String, dynamic> jsonSerialization) {
    return SettlementView(
      settlementId: jsonSerialization['settlementId'] as String,
      orderId: jsonSerialization['orderId'] as String,
      lotId: jsonSerialization['lotId'] as String,
      buyerActorId: jsonSerialization['buyerActorId'] as String,
      sellerActorId: jsonSerialization['sellerActorId'] as String,
      quantityGrams: jsonSerialization['quantityGrams'] as int,
      pricePerKgPaise: jsonSerialization['pricePerKgPaise'] as int,
      totalPaise: jsonSerialization['totalPaise'] as int,
      sellerPayablePaise: jsonSerialization['sellerPayablePaise'] as int,
      buyerRefundPaise: jsonSerialization['buyerRefundPaise'] as int,
      status: jsonSerialization['status'] as String,
      buyerLotId: jsonSerialization['buyerLotId'] as String?,
      sellerLotId: jsonSerialization['sellerLotId'] as String?,
      createdAt: jsonSerialization['createdAt'] as int,
      updatedAt: jsonSerialization['updatedAt'] as int,
    );
  }

  String settlementId;

  String orderId;

  String lotId;

  String buyerActorId;

  String sellerActorId;

  int quantityGrams;

  int pricePerKgPaise;

  int totalPaise;

  int sellerPayablePaise;

  int buyerRefundPaise;

  String status;

  String? buyerLotId;

  String? sellerLotId;

  int createdAt;

  int updatedAt;

  /// Returns a shallow copy of this [SettlementView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SettlementView copyWith({
    String? settlementId,
    String? orderId,
    String? lotId,
    String? buyerActorId,
    String? sellerActorId,
    int? quantityGrams,
    int? pricePerKgPaise,
    int? totalPaise,
    int? sellerPayablePaise,
    int? buyerRefundPaise,
    String? status,
    String? buyerLotId,
    String? sellerLotId,
    int? createdAt,
    int? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SettlementView',
      'settlementId': settlementId,
      'orderId': orderId,
      'lotId': lotId,
      'buyerActorId': buyerActorId,
      'sellerActorId': sellerActorId,
      'quantityGrams': quantityGrams,
      'pricePerKgPaise': pricePerKgPaise,
      'totalPaise': totalPaise,
      'sellerPayablePaise': sellerPayablePaise,
      'buyerRefundPaise': buyerRefundPaise,
      'status': status,
      if (buyerLotId != null) 'buyerLotId': buyerLotId,
      if (sellerLotId != null) 'sellerLotId': sellerLotId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SettlementView',
      'settlementId': settlementId,
      'orderId': orderId,
      'lotId': lotId,
      'buyerActorId': buyerActorId,
      'sellerActorId': sellerActorId,
      'quantityGrams': quantityGrams,
      'pricePerKgPaise': pricePerKgPaise,
      'totalPaise': totalPaise,
      'sellerPayablePaise': sellerPayablePaise,
      'buyerRefundPaise': buyerRefundPaise,
      'status': status,
      if (buyerLotId != null) 'buyerLotId': buyerLotId,
      if (sellerLotId != null) 'sellerLotId': sellerLotId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SettlementViewImpl extends SettlementView {
  _SettlementViewImpl({
    required String settlementId,
    required String orderId,
    required String lotId,
    required String buyerActorId,
    required String sellerActorId,
    required int quantityGrams,
    required int pricePerKgPaise,
    required int totalPaise,
    required int sellerPayablePaise,
    required int buyerRefundPaise,
    required String status,
    String? buyerLotId,
    String? sellerLotId,
    required int createdAt,
    required int updatedAt,
  }) : super._(
         settlementId: settlementId,
         orderId: orderId,
         lotId: lotId,
         buyerActorId: buyerActorId,
         sellerActorId: sellerActorId,
         quantityGrams: quantityGrams,
         pricePerKgPaise: pricePerKgPaise,
         totalPaise: totalPaise,
         sellerPayablePaise: sellerPayablePaise,
         buyerRefundPaise: buyerRefundPaise,
         status: status,
         buyerLotId: buyerLotId,
         sellerLotId: sellerLotId,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [SettlementView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SettlementView copyWith({
    String? settlementId,
    String? orderId,
    String? lotId,
    String? buyerActorId,
    String? sellerActorId,
    int? quantityGrams,
    int? pricePerKgPaise,
    int? totalPaise,
    int? sellerPayablePaise,
    int? buyerRefundPaise,
    String? status,
    Object? buyerLotId = _Undefined,
    Object? sellerLotId = _Undefined,
    int? createdAt,
    int? updatedAt,
  }) {
    return SettlementView(
      settlementId: settlementId ?? this.settlementId,
      orderId: orderId ?? this.orderId,
      lotId: lotId ?? this.lotId,
      buyerActorId: buyerActorId ?? this.buyerActorId,
      sellerActorId: sellerActorId ?? this.sellerActorId,
      quantityGrams: quantityGrams ?? this.quantityGrams,
      pricePerKgPaise: pricePerKgPaise ?? this.pricePerKgPaise,
      totalPaise: totalPaise ?? this.totalPaise,
      sellerPayablePaise: sellerPayablePaise ?? this.sellerPayablePaise,
      buyerRefundPaise: buyerRefundPaise ?? this.buyerRefundPaise,
      status: status ?? this.status,
      buyerLotId: buyerLotId is String? ? buyerLotId : this.buyerLotId,
      sellerLotId: sellerLotId is String? ? sellerLotId : this.sellerLotId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
