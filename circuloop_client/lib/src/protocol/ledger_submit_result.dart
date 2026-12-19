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

abstract class LedgerSubmitResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LedgerSubmitResult._({
    required this.accepted,
    required this.duplicate,
    required this.msgId,
    required this.messageType,
    required this.code,
    required this.detail,
    required this.entityId,
    required this.receipt,
    required this.notices,
    required this.seq,
    required this.status,
    required this.receiptSignature,
    required this.signerPublicKey,
  });

  factory LedgerSubmitResult({
    required bool accepted,
    required bool duplicate,
    required String msgId,
    required String messageType,
    required String code,
    required String detail,
    required String entityId,
    required String receipt,
    required List<String> notices,
    required int seq,
    required String status,
    required String receiptSignature,
    required String signerPublicKey,
  }) = _LedgerSubmitResultImpl;

  factory LedgerSubmitResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerSubmitResult(
      accepted: _isc.BoolJsonExtension.fromJson(jsonSerialization['accepted']),
      duplicate: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['duplicate'],
      ),
      msgId: jsonSerialization['msgId'] as String,
      messageType: jsonSerialization['messageType'] as String,
      code: jsonSerialization['code'] as String,
      detail: jsonSerialization['detail'] as String,
      entityId: jsonSerialization['entityId'] as String,
      receipt: jsonSerialization['receipt'] as String,
      notices: _im76q030.Protocol().deserialize<List<String>>(
        jsonSerialization['notices'],
      ),
      seq: jsonSerialization['seq'] as int,
      status: jsonSerialization['status'] as String,
      receiptSignature: jsonSerialization['receiptSignature'] as String,
      signerPublicKey: jsonSerialization['signerPublicKey'] as String,
    );
  }

  bool accepted;

  bool duplicate;

  String msgId;

  String messageType;

  String code;

  String detail;

  String entityId;

  String receipt;

  List<String> notices;

  int seq;

  String status;

  String receiptSignature;

  String signerPublicKey;

  /// Returns a shallow copy of this [LedgerSubmitResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LedgerSubmitResult copyWith({
    bool? accepted,
    bool? duplicate,
    String? msgId,
    String? messageType,
    String? code,
    String? detail,
    String? entityId,
    String? receipt,
    List<String>? notices,
    int? seq,
    String? status,
    String? receiptSignature,
    String? signerPublicKey,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerSubmitResult',
      'accepted': accepted,
      'duplicate': duplicate,
      'msgId': msgId,
      'messageType': messageType,
      'code': code,
      'detail': detail,
      'entityId': entityId,
      'receipt': receipt,
      'notices': notices.toJson(),
      'seq': seq,
      'status': status,
      'receiptSignature': receiptSignature,
      'signerPublicKey': signerPublicKey,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerSubmitResult',
      'accepted': accepted,
      'duplicate': duplicate,
      'msgId': msgId,
      'messageType': messageType,
      'code': code,
      'detail': detail,
      'entityId': entityId,
      'receipt': receipt,
      'notices': notices.toJson(),
      'seq': seq,
      'status': status,
      'receiptSignature': receiptSignature,
      'signerPublicKey': signerPublicKey,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LedgerSubmitResultImpl extends LedgerSubmitResult {
  _LedgerSubmitResultImpl({
    required bool accepted,
    required bool duplicate,
    required String msgId,
    required String messageType,
    required String code,
    required String detail,
    required String entityId,
    required String receipt,
    required List<String> notices,
    required int seq,
    required String status,
    required String receiptSignature,
    required String signerPublicKey,
  }) : super._(
         accepted: accepted,
         duplicate: duplicate,
         msgId: msgId,
         messageType: messageType,
         code: code,
         detail: detail,
         entityId: entityId,
         receipt: receipt,
         notices: notices,
         seq: seq,
         status: status,
         receiptSignature: receiptSignature,
         signerPublicKey: signerPublicKey,
       );

  /// Returns a shallow copy of this [LedgerSubmitResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LedgerSubmitResult copyWith({
    bool? accepted,
    bool? duplicate,
    String? msgId,
    String? messageType,
    String? code,
    String? detail,
    String? entityId,
    String? receipt,
    List<String>? notices,
    int? seq,
    String? status,
    String? receiptSignature,
    String? signerPublicKey,
  }) {
    return LedgerSubmitResult(
      accepted: accepted ?? this.accepted,
      duplicate: duplicate ?? this.duplicate,
      msgId: msgId ?? this.msgId,
      messageType: messageType ?? this.messageType,
      code: code ?? this.code,
      detail: detail ?? this.detail,
      entityId: entityId ?? this.entityId,
      receipt: receipt ?? this.receipt,
      notices: notices ?? this.notices.map((e0) => e0).toList(),
      seq: seq ?? this.seq,
      status: status ?? this.status,
      receiptSignature: receiptSignature ?? this.receiptSignature,
      signerPublicKey: signerPublicKey ?? this.signerPublicKey,
    );
  }
}
