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

abstract class ReputationView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReputationView._({
    required this.actorId,
    required this.score,
    required this.completedOrders,
    required this.disputesWon,
    required this.disputesPartial,
    required this.disputesLost,
    required this.canceledOrders,
    required this.updatedAt,
  });

  factory ReputationView({
    required String actorId,
    required int score,
    required int completedOrders,
    required int disputesWon,
    required int disputesPartial,
    required int disputesLost,
    required int canceledOrders,
    required int updatedAt,
  }) = _ReputationViewImpl;

  factory ReputationView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReputationView(
      actorId: jsonSerialization['actorId'] as String,
      score: jsonSerialization['score'] as int,
      completedOrders: jsonSerialization['completedOrders'] as int,
      disputesWon: jsonSerialization['disputesWon'] as int,
      disputesPartial: jsonSerialization['disputesPartial'] as int,
      disputesLost: jsonSerialization['disputesLost'] as int,
      canceledOrders: jsonSerialization['canceledOrders'] as int,
      updatedAt: jsonSerialization['updatedAt'] as int,
    );
  }

  String actorId;

  int score;

  int completedOrders;

  int disputesWon;

  int disputesPartial;

  int disputesLost;

  int canceledOrders;

  int updatedAt;

  /// Returns a shallow copy of this [ReputationView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReputationView copyWith({
    String? actorId,
    int? score,
    int? completedOrders,
    int? disputesWon,
    int? disputesPartial,
    int? disputesLost,
    int? canceledOrders,
    int? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReputationView',
      'actorId': actorId,
      'score': score,
      'completedOrders': completedOrders,
      'disputesWon': disputesWon,
      'disputesPartial': disputesPartial,
      'disputesLost': disputesLost,
      'canceledOrders': canceledOrders,
      'updatedAt': updatedAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReputationView',
      'actorId': actorId,
      'score': score,
      'completedOrders': completedOrders,
      'disputesWon': disputesWon,
      'disputesPartial': disputesPartial,
      'disputesLost': disputesLost,
      'canceledOrders': canceledOrders,
      'updatedAt': updatedAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ReputationViewImpl extends ReputationView {
  _ReputationViewImpl({
    required String actorId,
    required int score,
    required int completedOrders,
    required int disputesWon,
    required int disputesPartial,
    required int disputesLost,
    required int canceledOrders,
    required int updatedAt,
  }) : super._(
         actorId: actorId,
         score: score,
         completedOrders: completedOrders,
         disputesWon: disputesWon,
         disputesPartial: disputesPartial,
         disputesLost: disputesLost,
         canceledOrders: canceledOrders,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [ReputationView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReputationView copyWith({
    String? actorId,
    int? score,
    int? completedOrders,
    int? disputesWon,
    int? disputesPartial,
    int? disputesLost,
    int? canceledOrders,
    int? updatedAt,
  }) {
    return ReputationView(
      actorId: actorId ?? this.actorId,
      score: score ?? this.score,
      completedOrders: completedOrders ?? this.completedOrders,
      disputesWon: disputesWon ?? this.disputesWon,
      disputesPartial: disputesPartial ?? this.disputesPartial,
      disputesLost: disputesLost ?? this.disputesLost,
      canceledOrders: canceledOrders ?? this.canceledOrders,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
