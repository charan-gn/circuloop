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

abstract class CreditBalanceView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CreditBalanceView._({
    required this.actorId,
    required this.totalGrams,
    required this.vestedGrams,
    required this.availableGrams,
    required this.unvestedGrams,
    required this.asOf,
  });

  factory CreditBalanceView({
    required String actorId,
    required int totalGrams,
    required int vestedGrams,
    required int availableGrams,
    required int unvestedGrams,
    required int asOf,
  }) = _CreditBalanceViewImpl;

  factory CreditBalanceView.fromJson(Map<String, dynamic> jsonSerialization) {
    return CreditBalanceView(
      actorId: jsonSerialization['actorId'] as String,
      totalGrams: jsonSerialization['totalGrams'] as int,
      vestedGrams: jsonSerialization['vestedGrams'] as int,
      availableGrams: jsonSerialization['availableGrams'] as int,
      unvestedGrams: jsonSerialization['unvestedGrams'] as int,
      asOf: jsonSerialization['asOf'] as int,
    );
  }

  String actorId;

  int totalGrams;

  int vestedGrams;

  int availableGrams;

  int unvestedGrams;

  int asOf;

  /// Returns a shallow copy of this [CreditBalanceView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CreditBalanceView copyWith({
    String? actorId,
    int? totalGrams,
    int? vestedGrams,
    int? availableGrams,
    int? unvestedGrams,
    int? asOf,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CreditBalanceView',
      'actorId': actorId,
      'totalGrams': totalGrams,
      'vestedGrams': vestedGrams,
      'availableGrams': availableGrams,
      'unvestedGrams': unvestedGrams,
      'asOf': asOf,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CreditBalanceView',
      'actorId': actorId,
      'totalGrams': totalGrams,
      'vestedGrams': vestedGrams,
      'availableGrams': availableGrams,
      'unvestedGrams': unvestedGrams,
      'asOf': asOf,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CreditBalanceViewImpl extends CreditBalanceView {
  _CreditBalanceViewImpl({
    required String actorId,
    required int totalGrams,
    required int vestedGrams,
    required int availableGrams,
    required int unvestedGrams,
    required int asOf,
  }) : super._(
         actorId: actorId,
         totalGrams: totalGrams,
         vestedGrams: vestedGrams,
         availableGrams: availableGrams,
         unvestedGrams: unvestedGrams,
         asOf: asOf,
       );

  /// Returns a shallow copy of this [CreditBalanceView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CreditBalanceView copyWith({
    String? actorId,
    int? totalGrams,
    int? vestedGrams,
    int? availableGrams,
    int? unvestedGrams,
    int? asOf,
  }) {
    return CreditBalanceView(
      actorId: actorId ?? this.actorId,
      totalGrams: totalGrams ?? this.totalGrams,
      vestedGrams: vestedGrams ?? this.vestedGrams,
      availableGrams: availableGrams ?? this.availableGrams,
      unvestedGrams: unvestedGrams ?? this.unvestedGrams,
      asOf: asOf ?? this.asOf,
    );
  }
}
