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

abstract class NoticeView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  NoticeView._({
    required this.noticeId,
    required this.seq,
    required this.msgId,
    required this.actorId,
    required this.type,
    required this.messageType,
    required this.entityId,
    required this.sourceActorId,
    required this.payload,
    required this.signature,
    required this.signerPublicKey,
    required this.createdAt,
  });

  factory NoticeView({
    required String noticeId,
    required int seq,
    required String msgId,
    required String actorId,
    required String type,
    required String messageType,
    required String entityId,
    required String sourceActorId,
    required String payload,
    required String signature,
    required String signerPublicKey,
    required int createdAt,
  }) = _NoticeViewImpl;

  factory NoticeView.fromJson(Map<String, dynamic> jsonSerialization) {
    return NoticeView(
      noticeId: jsonSerialization['noticeId'] as String,
      seq: jsonSerialization['seq'] as int,
      msgId: jsonSerialization['msgId'] as String,
      actorId: jsonSerialization['actorId'] as String,
      type: jsonSerialization['type'] as String,
      messageType: jsonSerialization['messageType'] as String,
      entityId: jsonSerialization['entityId'] as String,
      sourceActorId: jsonSerialization['sourceActorId'] as String,
      payload: jsonSerialization['payload'] as String,
      signature: jsonSerialization['signature'] as String,
      signerPublicKey: jsonSerialization['signerPublicKey'] as String,
      createdAt: jsonSerialization['createdAt'] as int,
    );
  }

  String noticeId;

  int seq;

  String msgId;

  String actorId;

  String type;

  String messageType;

  String entityId;

  String sourceActorId;

  String payload;

  String signature;

  String signerPublicKey;

  int createdAt;

  /// Returns a shallow copy of this [NoticeView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  NoticeView copyWith({
    String? noticeId,
    int? seq,
    String? msgId,
    String? actorId,
    String? type,
    String? messageType,
    String? entityId,
    String? sourceActorId,
    String? payload,
    String? signature,
    String? signerPublicKey,
    int? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'NoticeView',
      'noticeId': noticeId,
      'seq': seq,
      'msgId': msgId,
      'actorId': actorId,
      'type': type,
      'messageType': messageType,
      'entityId': entityId,
      'sourceActorId': sourceActorId,
      'payload': payload,
      'signature': signature,
      'signerPublicKey': signerPublicKey,
      'createdAt': createdAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'NoticeView',
      'noticeId': noticeId,
      'seq': seq,
      'msgId': msgId,
      'actorId': actorId,
      'type': type,
      'messageType': messageType,
      'entityId': entityId,
      'sourceActorId': sourceActorId,
      'payload': payload,
      'signature': signature,
      'signerPublicKey': signerPublicKey,
      'createdAt': createdAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _NoticeViewImpl extends NoticeView {
  _NoticeViewImpl({
    required String noticeId,
    required int seq,
    required String msgId,
    required String actorId,
    required String type,
    required String messageType,
    required String entityId,
    required String sourceActorId,
    required String payload,
    required String signature,
    required String signerPublicKey,
    required int createdAt,
  }) : super._(
         noticeId: noticeId,
         seq: seq,
         msgId: msgId,
         actorId: actorId,
         type: type,
         messageType: messageType,
         entityId: entityId,
         sourceActorId: sourceActorId,
         payload: payload,
         signature: signature,
         signerPublicKey: signerPublicKey,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [NoticeView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  NoticeView copyWith({
    String? noticeId,
    int? seq,
    String? msgId,
    String? actorId,
    String? type,
    String? messageType,
    String? entityId,
    String? sourceActorId,
    String? payload,
    String? signature,
    String? signerPublicKey,
    int? createdAt,
  }) {
    return NoticeView(
      noticeId: noticeId ?? this.noticeId,
      seq: seq ?? this.seq,
      msgId: msgId ?? this.msgId,
      actorId: actorId ?? this.actorId,
      type: type ?? this.type,
      messageType: messageType ?? this.messageType,
      entityId: entityId ?? this.entityId,
      sourceActorId: sourceActorId ?? this.sourceActorId,
      payload: payload ?? this.payload,
      signature: signature ?? this.signature,
      signerPublicKey: signerPublicKey ?? this.signerPublicKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
