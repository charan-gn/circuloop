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

abstract class LedgerEntryView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LedgerEntryView._({
    required this.seq,
    required this.msgId,
    required this.type,
    required this.messageType,
    required this.actorId,
    required this.bytes,
    required this.bytesHex,
    required this.receivedAt,
    required this.status,
    required this.entityId,
    required this.receipt,
  });

  factory LedgerEntryView({
    required int seq,
    required String msgId,
    required String type,
    required String messageType,
    required String actorId,
    required List<int> bytes,
    required String bytesHex,
    required int receivedAt,
    required String status,
    required String entityId,
    required String receipt,
  }) = _LedgerEntryViewImpl;

  factory LedgerEntryView.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerEntryView(
      seq: jsonSerialization['seq'] as int,
      msgId: jsonSerialization['msgId'] as String,
      type: jsonSerialization['type'] as String,
      messageType: jsonSerialization['messageType'] as String,
      actorId: jsonSerialization['actorId'] as String,
      bytes: _im76q030.Protocol().deserialize<List<int>>(
        jsonSerialization['bytes'],
      ),
      bytesHex: jsonSerialization['bytesHex'] as String,
      receivedAt: jsonSerialization['receivedAt'] as int,
      status: jsonSerialization['status'] as String,
      entityId: jsonSerialization['entityId'] as String,
      receipt: jsonSerialization['receipt'] as String,
    );
  }

  int seq;

  String msgId;

  String type;

  String messageType;

  String actorId;

  List<int> bytes;

  String bytesHex;

  int receivedAt;

  String status;

  String entityId;

  String receipt;

  /// Returns a shallow copy of this [LedgerEntryView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LedgerEntryView copyWith({
    int? seq,
    String? msgId,
    String? type,
    String? messageType,
    String? actorId,
    List<int>? bytes,
    String? bytesHex,
    int? receivedAt,
    String? status,
    String? entityId,
    String? receipt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerEntryView',
      'seq': seq,
      'msgId': msgId,
      'type': type,
      'messageType': messageType,
      'actorId': actorId,
      'bytes': bytes.toJson(),
      'bytesHex': bytesHex,
      'receivedAt': receivedAt,
      'status': status,
      'entityId': entityId,
      'receipt': receipt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerEntryView',
      'seq': seq,
      'msgId': msgId,
      'type': type,
      'messageType': messageType,
      'actorId': actorId,
      'bytes': bytes.toJson(),
      'bytesHex': bytesHex,
      'receivedAt': receivedAt,
      'status': status,
      'entityId': entityId,
      'receipt': receipt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LedgerEntryViewImpl extends LedgerEntryView {
  _LedgerEntryViewImpl({
    required int seq,
    required String msgId,
    required String type,
    required String messageType,
    required String actorId,
    required List<int> bytes,
    required String bytesHex,
    required int receivedAt,
    required String status,
    required String entityId,
    required String receipt,
  }) : super._(
         seq: seq,
         msgId: msgId,
         type: type,
         messageType: messageType,
         actorId: actorId,
         bytes: bytes,
         bytesHex: bytesHex,
         receivedAt: receivedAt,
         status: status,
         entityId: entityId,
         receipt: receipt,
       );

  /// Returns a shallow copy of this [LedgerEntryView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LedgerEntryView copyWith({
    int? seq,
    String? msgId,
    String? type,
    String? messageType,
    String? actorId,
    List<int>? bytes,
    String? bytesHex,
    int? receivedAt,
    String? status,
    String? entityId,
    String? receipt,
  }) {
    return LedgerEntryView(
      seq: seq ?? this.seq,
      msgId: msgId ?? this.msgId,
      type: type ?? this.type,
      messageType: messageType ?? this.messageType,
      actorId: actorId ?? this.actorId,
      bytes: bytes ?? this.bytes.map((e0) => e0).toList(),
      bytesHex: bytesHex ?? this.bytesHex,
      receivedAt: receivedAt ?? this.receivedAt,
      status: status ?? this.status,
      entityId: entityId ?? this.entityId,
      receipt: receipt ?? this.receipt,
    );
  }
}
