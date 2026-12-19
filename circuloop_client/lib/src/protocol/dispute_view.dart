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

abstract class DisputeView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DisputeView._({
    required this.disputeId,
    required this.orderId,
    required this.openedByActorId,
    required this.reasonCode,
    required this.claimedGrams,
    required this.evidenceHash,
    required this.status,
    required this.autoOpened,
    this.receivedGrams,
    this.awardBuyerGrams,
    this.awardSellerGrams,
    this.resolvedByActorId,
    this.resolvedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  });

  factory DisputeView({
    required String disputeId,
    required String orderId,
    required String openedByActorId,
    required int reasonCode,
    required int claimedGrams,
    required String evidenceHash,
    required String status,
    required bool autoOpened,
    int? receivedGrams,
    int? awardBuyerGrams,
    int? awardSellerGrams,
    String? resolvedByActorId,
    int? resolvedAt,
    required int createdAt,
    required int updatedAt,
    required int version,
  }) = _DisputeViewImpl;

  factory DisputeView.fromJson(Map<String, dynamic> jsonSerialization) {
    return DisputeView(
      disputeId: jsonSerialization['disputeId'] as String,
      orderId: jsonSerialization['orderId'] as String,
      openedByActorId: jsonSerialization['openedByActorId'] as String,
      reasonCode: jsonSerialization['reasonCode'] as int,
      claimedGrams: jsonSerialization['claimedGrams'] as int,
      evidenceHash: jsonSerialization['evidenceHash'] as String,
      status: jsonSerialization['status'] as String,
      autoOpened: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['autoOpened'],
      ),
      receivedGrams: jsonSerialization['receivedGrams'] as int?,
      awardBuyerGrams: jsonSerialization['awardBuyerGrams'] as int?,
      awardSellerGrams: jsonSerialization['awardSellerGrams'] as int?,
      resolvedByActorId: jsonSerialization['resolvedByActorId'] as String?,
      resolvedAt: jsonSerialization['resolvedAt'] as int?,
      createdAt: jsonSerialization['createdAt'] as int,
      updatedAt: jsonSerialization['updatedAt'] as int,
      version: jsonSerialization['version'] as int,
    );
  }

  String disputeId;

  String orderId;

  String openedByActorId;

  int reasonCode;

  int claimedGrams;

  String evidenceHash;

  String status;

  bool autoOpened;

  int? receivedGrams;

  int? awardBuyerGrams;

  int? awardSellerGrams;

  String? resolvedByActorId;

  int? resolvedAt;

  int createdAt;

  int updatedAt;

  int version;

  /// Returns a shallow copy of this [DisputeView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DisputeView copyWith({
    String? disputeId,
    String? orderId,
    String? openedByActorId,
    int? reasonCode,
    int? claimedGrams,
    String? evidenceHash,
    String? status,
    bool? autoOpened,
    int? receivedGrams,
    int? awardBuyerGrams,
    int? awardSellerGrams,
    String? resolvedByActorId,
    int? resolvedAt,
    int? createdAt,
    int? updatedAt,
    int? version,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DisputeView',
      'disputeId': disputeId,
      'orderId': orderId,
      'openedByActorId': openedByActorId,
      'reasonCode': reasonCode,
      'claimedGrams': claimedGrams,
      'evidenceHash': evidenceHash,
      'status': status,
      'autoOpened': autoOpened,
      if (receivedGrams != null) 'receivedGrams': receivedGrams,
      if (awardBuyerGrams != null) 'awardBuyerGrams': awardBuyerGrams,
      if (awardSellerGrams != null) 'awardSellerGrams': awardSellerGrams,
      if (resolvedByActorId != null) 'resolvedByActorId': resolvedByActorId,
      if (resolvedAt != null) 'resolvedAt': resolvedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'version': version,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DisputeView',
      'disputeId': disputeId,
      'orderId': orderId,
      'openedByActorId': openedByActorId,
      'reasonCode': reasonCode,
      'claimedGrams': claimedGrams,
      'evidenceHash': evidenceHash,
      'status': status,
      'autoOpened': autoOpened,
      if (receivedGrams != null) 'receivedGrams': receivedGrams,
      if (awardBuyerGrams != null) 'awardBuyerGrams': awardBuyerGrams,
      if (awardSellerGrams != null) 'awardSellerGrams': awardSellerGrams,
      if (resolvedByActorId != null) 'resolvedByActorId': resolvedByActorId,
      if (resolvedAt != null) 'resolvedAt': resolvedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'version': version,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DisputeViewImpl extends DisputeView {
  _DisputeViewImpl({
    required String disputeId,
    required String orderId,
    required String openedByActorId,
    required int reasonCode,
    required int claimedGrams,
    required String evidenceHash,
    required String status,
    required bool autoOpened,
    int? receivedGrams,
    int? awardBuyerGrams,
    int? awardSellerGrams,
    String? resolvedByActorId,
    int? resolvedAt,
    required int createdAt,
    required int updatedAt,
    required int version,
  }) : super._(
         disputeId: disputeId,
         orderId: orderId,
         openedByActorId: openedByActorId,
         reasonCode: reasonCode,
         claimedGrams: claimedGrams,
         evidenceHash: evidenceHash,
         status: status,
         autoOpened: autoOpened,
         receivedGrams: receivedGrams,
         awardBuyerGrams: awardBuyerGrams,
         awardSellerGrams: awardSellerGrams,
         resolvedByActorId: resolvedByActorId,
         resolvedAt: resolvedAt,
         createdAt: createdAt,
         updatedAt: updatedAt,
         version: version,
       );

  /// Returns a shallow copy of this [DisputeView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DisputeView copyWith({
    String? disputeId,
    String? orderId,
    String? openedByActorId,
    int? reasonCode,
    int? claimedGrams,
    String? evidenceHash,
    String? status,
    bool? autoOpened,
    Object? receivedGrams = _Undefined,
    Object? awardBuyerGrams = _Undefined,
    Object? awardSellerGrams = _Undefined,
    Object? resolvedByActorId = _Undefined,
    Object? resolvedAt = _Undefined,
    int? createdAt,
    int? updatedAt,
    int? version,
  }) {
    return DisputeView(
      disputeId: disputeId ?? this.disputeId,
      orderId: orderId ?? this.orderId,
      openedByActorId: openedByActorId ?? this.openedByActorId,
      reasonCode: reasonCode ?? this.reasonCode,
      claimedGrams: claimedGrams ?? this.claimedGrams,
      evidenceHash: evidenceHash ?? this.evidenceHash,
      status: status ?? this.status,
      autoOpened: autoOpened ?? this.autoOpened,
      receivedGrams: receivedGrams is int? ? receivedGrams : this.receivedGrams,
      awardBuyerGrams: awardBuyerGrams is int?
          ? awardBuyerGrams
          : this.awardBuyerGrams,
      awardSellerGrams: awardSellerGrams is int?
          ? awardSellerGrams
          : this.awardSellerGrams,
      resolvedByActorId: resolvedByActorId is String?
          ? resolvedByActorId
          : this.resolvedByActorId,
      resolvedAt: resolvedAt is int? ? resolvedAt : this.resolvedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
    );
  }
}
