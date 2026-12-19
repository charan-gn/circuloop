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

abstract class CreditBucketView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CreditBucketView._({
    required this.bucketId,
    required this.ownerActorId,
    this.lotId,
    required this.totalGrams,
    required this.remainingGrams,
    required this.vestedGrams,
    required this.availableGrams,
    required this.vestingStart,
    required this.vestingDurationSecs,
    required this.vestsAt,
    required this.createdAt,
  });

  factory CreditBucketView({
    required String bucketId,
    required String ownerActorId,
    String? lotId,
    required int totalGrams,
    required int remainingGrams,
    required int vestedGrams,
    required int availableGrams,
    required int vestingStart,
    required int vestingDurationSecs,
    required int vestsAt,
    required int createdAt,
  }) = _CreditBucketViewImpl;

  factory CreditBucketView.fromJson(Map<String, dynamic> jsonSerialization) {
    return CreditBucketView(
      bucketId: jsonSerialization['bucketId'] as String,
      ownerActorId: jsonSerialization['ownerActorId'] as String,
      lotId: jsonSerialization['lotId'] as String?,
      totalGrams: jsonSerialization['totalGrams'] as int,
      remainingGrams: jsonSerialization['remainingGrams'] as int,
      vestedGrams: jsonSerialization['vestedGrams'] as int,
      availableGrams: jsonSerialization['availableGrams'] as int,
      vestingStart: jsonSerialization['vestingStart'] as int,
      vestingDurationSecs: jsonSerialization['vestingDurationSecs'] as int,
      vestsAt: jsonSerialization['vestsAt'] as int,
      createdAt: jsonSerialization['createdAt'] as int,
    );
  }

  String bucketId;

  String ownerActorId;

  String? lotId;

  int totalGrams;

  int remainingGrams;

  int vestedGrams;

  int availableGrams;

  int vestingStart;

  int vestingDurationSecs;

  int vestsAt;

  int createdAt;

  /// Returns a shallow copy of this [CreditBucketView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CreditBucketView copyWith({
    String? bucketId,
    String? ownerActorId,
    String? lotId,
    int? totalGrams,
    int? remainingGrams,
    int? vestedGrams,
    int? availableGrams,
    int? vestingStart,
    int? vestingDurationSecs,
    int? vestsAt,
    int? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CreditBucketView',
      'bucketId': bucketId,
      'ownerActorId': ownerActorId,
      if (lotId != null) 'lotId': lotId,
      'totalGrams': totalGrams,
      'remainingGrams': remainingGrams,
      'vestedGrams': vestedGrams,
      'availableGrams': availableGrams,
      'vestingStart': vestingStart,
      'vestingDurationSecs': vestingDurationSecs,
      'vestsAt': vestsAt,
      'createdAt': createdAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CreditBucketView',
      'bucketId': bucketId,
      'ownerActorId': ownerActorId,
      if (lotId != null) 'lotId': lotId,
      'totalGrams': totalGrams,
      'remainingGrams': remainingGrams,
      'vestedGrams': vestedGrams,
      'availableGrams': availableGrams,
      'vestingStart': vestingStart,
      'vestingDurationSecs': vestingDurationSecs,
      'vestsAt': vestsAt,
      'createdAt': createdAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CreditBucketViewImpl extends CreditBucketView {
  _CreditBucketViewImpl({
    required String bucketId,
    required String ownerActorId,
    String? lotId,
    required int totalGrams,
    required int remainingGrams,
    required int vestedGrams,
    required int availableGrams,
    required int vestingStart,
    required int vestingDurationSecs,
    required int vestsAt,
    required int createdAt,
  }) : super._(
         bucketId: bucketId,
         ownerActorId: ownerActorId,
         lotId: lotId,
         totalGrams: totalGrams,
         remainingGrams: remainingGrams,
         vestedGrams: vestedGrams,
         availableGrams: availableGrams,
         vestingStart: vestingStart,
         vestingDurationSecs: vestingDurationSecs,
         vestsAt: vestsAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CreditBucketView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CreditBucketView copyWith({
    String? bucketId,
    String? ownerActorId,
    Object? lotId = _Undefined,
    int? totalGrams,
    int? remainingGrams,
    int? vestedGrams,
    int? availableGrams,
    int? vestingStart,
    int? vestingDurationSecs,
    int? vestsAt,
    int? createdAt,
  }) {
    return CreditBucketView(
      bucketId: bucketId ?? this.bucketId,
      ownerActorId: ownerActorId ?? this.ownerActorId,
      lotId: lotId is String? ? lotId : this.lotId,
      totalGrams: totalGrams ?? this.totalGrams,
      remainingGrams: remainingGrams ?? this.remainingGrams,
      vestedGrams: vestedGrams ?? this.vestedGrams,
      availableGrams: availableGrams ?? this.availableGrams,
      vestingStart: vestingStart ?? this.vestingStart,
      vestingDurationSecs: vestingDurationSecs ?? this.vestingDurationSecs,
      vestsAt: vestsAt ?? this.vestsAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
