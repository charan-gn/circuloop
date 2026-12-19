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

abstract class LotEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LotEvent._({
    this.id,
    required this.lotId,
    required this.eventType,
    required this.actorId,
    required this.seq,
    required this.msgId,
    this.parentLotIds,
    this.childLotIds,
    required this.weightG,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory LotEvent({
    int? id,
    required String lotId,
    required String eventType,
    required String actorId,
    required int seq,
    required String msgId,
    List<String>? parentLotIds,
    List<String>? childLotIds,
    required int weightG,
    DateTime? createdAt,
  }) = _LotEventImpl;

  factory LotEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return LotEvent(
      id: jsonSerialization['id'] as int?,
      lotId: jsonSerialization['lotId'] as String,
      eventType: jsonSerialization['eventType'] as String,
      actorId: jsonSerialization['actorId'] as String,
      seq: jsonSerialization['seq'] as int,
      msgId: jsonSerialization['msgId'] as String,
      parentLotIds: jsonSerialization['parentLotIds'] == null
          ? null
          : _im76q030.Protocol().deserialize<List<String>>(
              jsonSerialization['parentLotIds'],
            ),
      childLotIds: jsonSerialization['childLotIds'] == null
          ? null
          : _im76q030.Protocol().deserialize<List<String>>(
              jsonSerialization['childLotIds'],
            ),
      weightG: jsonSerialization['weightG'] as int,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String lotId;

  String eventType;

  String actorId;

  int seq;

  String msgId;

  List<String>? parentLotIds;

  List<String>? childLotIds;

  int weightG;

  DateTime createdAt;

  /// Returns a shallow copy of this [LotEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LotEvent copyWith({
    int? id,
    String? lotId,
    String? eventType,
    String? actorId,
    int? seq,
    String? msgId,
    List<String>? parentLotIds = const _isc.$UndefinedList<String>(),
    List<String>? childLotIds = const _isc.$UndefinedList<String>(),
    int? weightG,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LotEvent',
      if (id != null) 'id': id,
      'lotId': lotId,
      'eventType': eventType,
      'actorId': actorId,
      'seq': seq,
      'msgId': msgId,
      if (parentLotIds != null) 'parentLotIds': parentLotIds?.toJson(),
      if (childLotIds != null) 'childLotIds': childLotIds?.toJson(),
      'weightG': weightG,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LotEvent',
      if (id != null) 'id': id,
      'lotId': lotId,
      'eventType': eventType,
      'actorId': actorId,
      'seq': seq,
      'msgId': msgId,
      if (parentLotIds != null) 'parentLotIds': parentLotIds?.toJson(),
      if (childLotIds != null) 'childLotIds': childLotIds?.toJson(),
      'weightG': weightG,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LotEventImpl extends LotEvent {
  _LotEventImpl({
    int? id,
    required String lotId,
    required String eventType,
    required String actorId,
    required int seq,
    required String msgId,
    List<String>? parentLotIds,
    List<String>? childLotIds,
    required int weightG,
    DateTime? createdAt,
  }) : super._(
         id: id,
         lotId: lotId,
         eventType: eventType,
         actorId: actorId,
         seq: seq,
         msgId: msgId,
         parentLotIds: parentLotIds,
         childLotIds: childLotIds,
         weightG: weightG,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [LotEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LotEvent copyWith({
    Object? id = _Undefined,
    String? lotId,
    String? eventType,
    String? actorId,
    int? seq,
    String? msgId,
    List<String>? parentLotIds = const _isc.$UndefinedList<String>(),
    List<String>? childLotIds = const _isc.$UndefinedList<String>(),
    int? weightG,
    DateTime? createdAt,
  }) {
    return LotEvent(
      id: id is int? ? id : this.id,
      lotId: lotId ?? this.lotId,
      eventType: eventType ?? this.eventType,
      actorId: actorId ?? this.actorId,
      seq: seq ?? this.seq,
      msgId: msgId ?? this.msgId,
      parentLotIds: parentLotIds is _isc.UndefinedSentinel
          ? this.parentLotIds?.map((e0) => e0).toList()
          : parentLotIds,
      childLotIds: childLotIds is _isc.UndefinedSentinel
          ? this.childLotIds?.map((e0) => e0).toList()
          : childLotIds,
      weightG: weightG ?? this.weightG,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
