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

abstract class ReceiptView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReceiptView._({
    required this.msgId,
    required this.seq,
    required this.status,
    required this.messageType,
    required this.actorId,
    required this.entityId,
    required this.receipt,
    required this.notices,
    required this.payload,
    required this.signature,
    required this.signerPublicKey,
    required this.createdAt,
  });

  factory ReceiptView({
    required String msgId,
    required int seq,
    required String status,
    required String messageType,
    required String actorId,
    required String entityId,
    required String receipt,
    required List<String> notices,
    required String payload,
    required String signature,
    required String signerPublicKey,
    required int createdAt,
  }) = _ReceiptViewImpl;

  factory ReceiptView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReceiptView(
      msgId: jsonSerialization['msgId'] as String,
      seq: jsonSerialization['seq'] as int,
      status: jsonSerialization['status'] as String,
      messageType: jsonSerialization['messageType'] as String,
      actorId: jsonSerialization['actorId'] as String,
      entityId: jsonSerialization['entityId'] as String,
      receipt: jsonSerialization['receipt'] as String,
      notices: _im76q030.Protocol().deserialize<List<String>>(
        jsonSerialization['notices'],
      ),
      payload: jsonSerialization['payload'] as String,
      signature: jsonSerialization['signature'] as String,
      signerPublicKey: jsonSerialization['signerPublicKey'] as String,
      createdAt: jsonSerialization['createdAt'] as int,
    );
  }

  String msgId;

  int seq;

  String status;

  String messageType;

  String actorId;

  String entityId;

  String receipt;

  List<String> notices;

  String payload;

  String signature;

  String signerPublicKey;

  int createdAt;

  /// Returns a shallow copy of this [ReceiptView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReceiptView copyWith({
    String? msgId,
    int? seq,
    String? status,
    String? messageType,
    String? actorId,
    String? entityId,
    String? receipt,
    List<String>? notices,
    String? payload,
    String? signature,
    String? signerPublicKey,
    int? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReceiptView',
      'msgId': msgId,
      'seq': seq,
      'status': status,
      'messageType': messageType,
      'actorId': actorId,
      'entityId': entityId,
      'receipt': receipt,
      'notices': notices.toJson(),
      'payload': payload,
      'signature': signature,
      'signerPublicKey': signerPublicKey,
      'createdAt': createdAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReceiptView',
      'msgId': msgId,
      'seq': seq,
      'status': status,
      'messageType': messageType,
      'actorId': actorId,
      'entityId': entityId,
      'receipt': receipt,
      'notices': notices.toJson(),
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

class _ReceiptViewImpl extends ReceiptView {
  _ReceiptViewImpl({
    required String msgId,
    required int seq,
    required String status,
    required String messageType,
    required String actorId,
    required String entityId,
    required String receipt,
    required List<String> notices,
    required String payload,
    required String signature,
    required String signerPublicKey,
    required int createdAt,
  }) : super._(
         msgId: msgId,
         seq: seq,
         status: status,
         messageType: messageType,
         actorId: actorId,
         entityId: entityId,
         receipt: receipt,
         notices: notices,
         payload: payload,
         signature: signature,
         signerPublicKey: signerPublicKey,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ReceiptView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReceiptView copyWith({
    String? msgId,
    int? seq,
    String? status,
    String? messageType,
    String? actorId,
    String? entityId,
    String? receipt,
    List<String>? notices,
    String? payload,
    String? signature,
    String? signerPublicKey,
    int? createdAt,
  }) {
    return ReceiptView(
      msgId: msgId ?? this.msgId,
      seq: seq ?? this.seq,
      status: status ?? this.status,
      messageType: messageType ?? this.messageType,
      actorId: actorId ?? this.actorId,
      entityId: entityId ?? this.entityId,
      receipt: receipt ?? this.receipt,
      notices: notices ?? this.notices.map((e0) => e0).toList(),
      payload: payload ?? this.payload,
      signature: signature ?? this.signature,
      signerPublicKey: signerPublicKey ?? this.signerPublicKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
