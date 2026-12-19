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

abstract class CreditEventView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CreditEventView._({
    required this.eventId,
    required this.type,
    required this.actorId,
    this.counterpartyActorId,
    required this.grams,
    this.lotId,
    required this.msgId,
    required this.createdAt,
  });

  factory CreditEventView({
    required String eventId,
    required String type,
    required String actorId,
    String? counterpartyActorId,
    required int grams,
    String? lotId,
    required String msgId,
    required int createdAt,
  }) = _CreditEventViewImpl;

  factory CreditEventView.fromJson(Map<String, dynamic> jsonSerialization) {
    return CreditEventView(
      eventId: jsonSerialization['eventId'] as String,
      type: jsonSerialization['type'] as String,
      actorId: jsonSerialization['actorId'] as String,
      counterpartyActorId: jsonSerialization['counterpartyActorId'] as String?,
      grams: jsonSerialization['grams'] as int,
      lotId: jsonSerialization['lotId'] as String?,
      msgId: jsonSerialization['msgId'] as String,
      createdAt: jsonSerialization['createdAt'] as int,
    );
  }

  String eventId;

  String type;

  String actorId;

  String? counterpartyActorId;

  int grams;

  String? lotId;

  String msgId;

  int createdAt;

  /// Returns a shallow copy of this [CreditEventView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CreditEventView copyWith({
    String? eventId,
    String? type,
    String? actorId,
    String? counterpartyActorId,
    int? grams,
    String? lotId,
    String? msgId,
    int? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CreditEventView',
      'eventId': eventId,
      'type': type,
      'actorId': actorId,
      if (counterpartyActorId != null)
        'counterpartyActorId': counterpartyActorId,
      'grams': grams,
      if (lotId != null) 'lotId': lotId,
      'msgId': msgId,
      'createdAt': createdAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CreditEventView',
      'eventId': eventId,
      'type': type,
      'actorId': actorId,
      if (counterpartyActorId != null)
        'counterpartyActorId': counterpartyActorId,
      'grams': grams,
      if (lotId != null) 'lotId': lotId,
      'msgId': msgId,
      'createdAt': createdAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CreditEventViewImpl extends CreditEventView {
  _CreditEventViewImpl({
    required String eventId,
    required String type,
    required String actorId,
    String? counterpartyActorId,
    required int grams,
    String? lotId,
    required String msgId,
    required int createdAt,
  }) : super._(
         eventId: eventId,
         type: type,
         actorId: actorId,
         counterpartyActorId: counterpartyActorId,
         grams: grams,
         lotId: lotId,
         msgId: msgId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CreditEventView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CreditEventView copyWith({
    String? eventId,
    String? type,
    String? actorId,
    Object? counterpartyActorId = _Undefined,
    int? grams,
    Object? lotId = _Undefined,
    String? msgId,
    int? createdAt,
  }) {
    return CreditEventView(
      eventId: eventId ?? this.eventId,
      type: type ?? this.type,
      actorId: actorId ?? this.actorId,
      counterpartyActorId: counterpartyActorId is String?
          ? counterpartyActorId
          : this.counterpartyActorId,
      grams: grams ?? this.grams,
      lotId: lotId is String? ? lotId : this.lotId,
      msgId: msgId ?? this.msgId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
