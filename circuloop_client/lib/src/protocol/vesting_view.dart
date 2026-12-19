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
import 'package:circuloop_client/src/protocol/protocol.dart' as _im76q030;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'credit_bucket_view.dart' as _ic4lgga2;

abstract class VestingView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VestingView._({
    required this.actorId,
    required this.asOf,
    required this.totalGrams,
    required this.vestedGrams,
    required this.availableGrams,
    required this.unvestedGrams,
    required this.buckets,
  });

  factory VestingView({
    required String actorId,
    required int asOf,
    required int totalGrams,
    required int vestedGrams,
    required int availableGrams,
    required int unvestedGrams,
    required List<_ic4lgga2.CreditBucketView> buckets,
  }) = _VestingViewImpl;

  factory VestingView.fromJson(Map<String, dynamic> jsonSerialization) {
    return VestingView(
      actorId: jsonSerialization['actorId'] as String,
      asOf: jsonSerialization['asOf'] as int,
      totalGrams: jsonSerialization['totalGrams'] as int,
      vestedGrams: jsonSerialization['vestedGrams'] as int,
      availableGrams: jsonSerialization['availableGrams'] as int,
      unvestedGrams: jsonSerialization['unvestedGrams'] as int,
      buckets: _im76q030.Protocol()
          .deserialize<List<_ic4lgga2.CreditBucketView>>(
            jsonSerialization['buckets'],
          ),
    );
  }

  String actorId;

  int asOf;

  int totalGrams;

  int vestedGrams;

  int availableGrams;

  int unvestedGrams;

  List<_ic4lgga2.CreditBucketView> buckets;

  /// Returns a shallow copy of this [VestingView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VestingView copyWith({
    String? actorId,
    int? asOf,
    int? totalGrams,
    int? vestedGrams,
    int? availableGrams,
    int? unvestedGrams,
    List<_ic4lgga2.CreditBucketView>? buckets,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VestingView',
      'actorId': actorId,
      'asOf': asOf,
      'totalGrams': totalGrams,
      'vestedGrams': vestedGrams,
      'availableGrams': availableGrams,
      'unvestedGrams': unvestedGrams,
      'buckets': buckets.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VestingView',
      'actorId': actorId,
      'asOf': asOf,
      'totalGrams': totalGrams,
      'vestedGrams': vestedGrams,
      'availableGrams': availableGrams,
      'unvestedGrams': unvestedGrams,
      'buckets': buckets.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _VestingViewImpl extends VestingView {
  _VestingViewImpl({
    required String actorId,
    required int asOf,
    required int totalGrams,
    required int vestedGrams,
    required int availableGrams,
    required int unvestedGrams,
    required List<_ic4lgga2.CreditBucketView> buckets,
  }) : super._(
         actorId: actorId,
         asOf: asOf,
         totalGrams: totalGrams,
         vestedGrams: vestedGrams,
         availableGrams: availableGrams,
         unvestedGrams: unvestedGrams,
         buckets: buckets,
       );

  /// Returns a shallow copy of this [VestingView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VestingView copyWith({
    String? actorId,
    int? asOf,
    int? totalGrams,
    int? vestedGrams,
    int? availableGrams,
    int? unvestedGrams,
    List<_ic4lgga2.CreditBucketView>? buckets,
  }) {
    return VestingView(
      actorId: actorId ?? this.actorId,
      asOf: asOf ?? this.asOf,
      totalGrams: totalGrams ?? this.totalGrams,
      vestedGrams: vestedGrams ?? this.vestedGrams,
      availableGrams: availableGrams ?? this.availableGrams,
      unvestedGrams: unvestedGrams ?? this.unvestedGrams,
      buckets: buckets ?? this.buckets.map((e0) => e0.copyWith()).toList(),
    );
  }
}
