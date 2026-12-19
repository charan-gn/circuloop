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

abstract class OrderView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OrderView._({
    required this.orderId,
    required this.listingId,
    required this.lotId,
    required this.buyerActorId,
    required this.sellerActorId,
    required this.quantityGrams,
    required this.pricePerKgPaise,
    required this.totalPaise,
    required this.status,
    required this.expiresAt,
    this.settlementId,
    this.disputeId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderView({
    required String orderId,
    required String listingId,
    required String lotId,
    required String buyerActorId,
    required String sellerActorId,
    required int quantityGrams,
    required int pricePerKgPaise,
    required int totalPaise,
    required String status,
    required int expiresAt,
    String? settlementId,
    String? disputeId,
    required int createdAt,
    required int updatedAt,
  }) = _OrderViewImpl;

  factory OrderView.fromJson(Map<String, dynamic> jsonSerialization) {
    return OrderView(
      orderId: jsonSerialization['orderId'] as String,
      listingId: jsonSerialization['listingId'] as String,
      lotId: jsonSerialization['lotId'] as String,
      buyerActorId: jsonSerialization['buyerActorId'] as String,
      sellerActorId: jsonSerialization['sellerActorId'] as String,
      quantityGrams: jsonSerialization['quantityGrams'] as int,
      pricePerKgPaise: jsonSerialization['pricePerKgPaise'] as int,
      totalPaise: jsonSerialization['totalPaise'] as int,
      status: jsonSerialization['status'] as String,
      expiresAt: jsonSerialization['expiresAt'] as int,
      settlementId: jsonSerialization['settlementId'] as String?,
      disputeId: jsonSerialization['disputeId'] as String?,
      createdAt: jsonSerialization['createdAt'] as int,
      updatedAt: jsonSerialization['updatedAt'] as int,
    );
  }

  String orderId;

  String listingId;

  String lotId;

  String buyerActorId;

  String sellerActorId;

  int quantityGrams;

  int pricePerKgPaise;

  int totalPaise;

  String status;

  int expiresAt;

  String? settlementId;

  String? disputeId;

  int createdAt;

  int updatedAt;

  /// Returns a shallow copy of this [OrderView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OrderView copyWith({
    String? orderId,
    String? listingId,
    String? lotId,
    String? buyerActorId,
    String? sellerActorId,
    int? quantityGrams,
    int? pricePerKgPaise,
    int? totalPaise,
    String? status,
    int? expiresAt,
    String? settlementId,
    String? disputeId,
    int? createdAt,
    int? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OrderView',
      'orderId': orderId,
      'listingId': listingId,
      'lotId': lotId,
      'buyerActorId': buyerActorId,
      'sellerActorId': sellerActorId,
      'quantityGrams': quantityGrams,
      'pricePerKgPaise': pricePerKgPaise,
      'totalPaise': totalPaise,
      'status': status,
      'expiresAt': expiresAt,
      if (settlementId != null) 'settlementId': settlementId,
      if (disputeId != null) 'disputeId': disputeId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OrderView',
      'orderId': orderId,
      'listingId': listingId,
      'lotId': lotId,
      'buyerActorId': buyerActorId,
      'sellerActorId': sellerActorId,
      'quantityGrams': quantityGrams,
      'pricePerKgPaise': pricePerKgPaise,
      'totalPaise': totalPaise,
      'status': status,
      'expiresAt': expiresAt,
      if (settlementId != null) 'settlementId': settlementId,
      if (disputeId != null) 'disputeId': disputeId,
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

class _OrderViewImpl extends OrderView {
  _OrderViewImpl({
    required String orderId,
    required String listingId,
    required String lotId,
    required String buyerActorId,
    required String sellerActorId,
    required int quantityGrams,
    required int pricePerKgPaise,
    required int totalPaise,
    required String status,
    required int expiresAt,
    String? settlementId,
    String? disputeId,
    required int createdAt,
    required int updatedAt,
  }) : super._(
         orderId: orderId,
         listingId: listingId,
         lotId: lotId,
         buyerActorId: buyerActorId,
         sellerActorId: sellerActorId,
         quantityGrams: quantityGrams,
         pricePerKgPaise: pricePerKgPaise,
         totalPaise: totalPaise,
         status: status,
         expiresAt: expiresAt,
         settlementId: settlementId,
         disputeId: disputeId,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [OrderView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OrderView copyWith({
    String? orderId,
    String? listingId,
    String? lotId,
    String? buyerActorId,
    String? sellerActorId,
    int? quantityGrams,
    int? pricePerKgPaise,
    int? totalPaise,
    String? status,
    int? expiresAt,
    Object? settlementId = _Undefined,
    Object? disputeId = _Undefined,
    int? createdAt,
    int? updatedAt,
  }) {
    return OrderView(
      orderId: orderId ?? this.orderId,
      listingId: listingId ?? this.listingId,
      lotId: lotId ?? this.lotId,
      buyerActorId: buyerActorId ?? this.buyerActorId,
      sellerActorId: sellerActorId ?? this.sellerActorId,
      quantityGrams: quantityGrams ?? this.quantityGrams,
      pricePerKgPaise: pricePerKgPaise ?? this.pricePerKgPaise,
      totalPaise: totalPaise ?? this.totalPaise,
      status: status ?? this.status,
      expiresAt: expiresAt ?? this.expiresAt,
      settlementId: settlementId is String? ? settlementId : this.settlementId,
      disputeId: disputeId is String? ? disputeId : this.disputeId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
