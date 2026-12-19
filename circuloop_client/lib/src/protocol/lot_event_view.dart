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

abstract class LotEventView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LotEventView._({
    required this.eventId,
    required this.seq,
    required this.msgId,
    required this.lotId,
    this.relatedLotId,
    required this.type,
    required this.eventType,
    required this.actorId,
    required this.grams,
    required this.payload,
    required this.createdAt,
  });

  factory LotEventView({
    required String eventId,
    required int seq,
    required String msgId,
    required String lotId,
    String? relatedLotId,
    required String type,
    required String eventType,
    required String actorId,
    required int grams,
    required String payload,
    required int createdAt,
  }) = _LotEventViewImpl;

  factory LotEventView.fromJson(Map<String, dynamic> jsonSerialization) {
    return LotEventView(
      eventId: jsonSerialization['eventId'] as String,
      seq: jsonSerialization['seq'] as int,
      msgId: jsonSerialization['msgId'] as String,
      lotId: jsonSerialization['lotId'] as String,
      relatedLotId: jsonSerialization['relatedLotId'] as String?,
      type: jsonSerialization['type'] as String,
      eventType: jsonSerialization['eventType'] as String,
      actorId: jsonSerialization['actorId'] as String,
      grams: jsonSerialization['grams'] as int,
      payload: jsonSerialization['payload'] as String,
      createdAt: jsonSerialization['createdAt'] as int,
    );
  }

  String eventId;

  int seq;

  String msgId;

  String lotId;

  String? relatedLotId;

  String type;

  String eventType;

  String actorId;

  int grams;

  String payload;

  int createdAt;

  /// Returns a shallow copy of this [LotEventView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LotEventView copyWith({
    String? eventId,
    int? seq,
    String? msgId,
    String? lotId,
    String? relatedLotId,
    String? type,
    String? eventType,
    String? actorId,
    int? grams,
    String? payload,
    int? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LotEventView',
      'eventId': eventId,
      'seq': seq,
      'msgId': msgId,
      'lotId': lotId,
      if (relatedLotId != null) 'relatedLotId': relatedLotId,
      'type': type,
      'eventType': eventType,
      'actorId': actorId,
      'grams': grams,
      'payload': payload,
      'createdAt': createdAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LotEventView',
      'eventId': eventId,
      'seq': seq,
      'msgId': msgId,
      'lotId': lotId,
      if (relatedLotId != null) 'relatedLotId': relatedLotId,
      'type': type,
      'eventType': eventType,
      'actorId': actorId,
      'grams': grams,
      'payload': payload,
      'createdAt': createdAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LotEventViewImpl extends LotEventView {
  _LotEventViewImpl({
    required String eventId,
    required int seq,
    required String msgId,
    required String lotId,
    String? relatedLotId,
    required String type,
    required String eventType,
    required String actorId,
    required int grams,
    required String payload,
    required int createdAt,
  }) : super._(
         eventId: eventId,
         seq: seq,
         msgId: msgId,
         lotId: lotId,
         relatedLotId: relatedLotId,
         type: type,
         eventType: eventType,
         actorId: actorId,
         grams: grams,
         payload: payload,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [LotEventView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LotEventView copyWith({
    String? eventId,
    int? seq,
    String? msgId,
    String? lotId,
    Object? relatedLotId = _Undefined,
    String? type,
    String? eventType,
    String? actorId,
    int? grams,
    String? payload,
    int? createdAt,
  }) {
    return LotEventView(
      eventId: eventId ?? this.eventId,
      seq: seq ?? this.seq,
      msgId: msgId ?? this.msgId,
      lotId: lotId ?? this.lotId,
      relatedLotId: relatedLotId is String? ? relatedLotId : this.relatedLotId,
      type: type ?? this.type,
      eventType: eventType ?? this.eventType,
      actorId: actorId ?? this.actorId,
      grams: grams ?? this.grams,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
