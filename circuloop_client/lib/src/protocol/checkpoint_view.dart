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

abstract class CheckpointView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CheckpointView._({
    required this.seq,
    required this.prevHash,
    required this.headHash,
    required this.msgId,
    required this.payload,
    required this.signature,
    required this.signerPublicKey,
    required this.createdAt,
  });

  factory CheckpointView({
    required int seq,
    required String prevHash,
    required String headHash,
    required String msgId,
    required String payload,
    required String signature,
    required String signerPublicKey,
    required int createdAt,
  }) = _CheckpointViewImpl;

  factory CheckpointView.fromJson(Map<String, dynamic> jsonSerialization) {
    return CheckpointView(
      seq: jsonSerialization['seq'] as int,
      prevHash: jsonSerialization['prevHash'] as String,
      headHash: jsonSerialization['headHash'] as String,
      msgId: jsonSerialization['msgId'] as String,
      payload: jsonSerialization['payload'] as String,
      signature: jsonSerialization['signature'] as String,
      signerPublicKey: jsonSerialization['signerPublicKey'] as String,
      createdAt: jsonSerialization['createdAt'] as int,
    );
  }

  int seq;

  String prevHash;

  String headHash;

  String msgId;

  String payload;

  String signature;

  String signerPublicKey;

  int createdAt;

  /// Returns a shallow copy of this [CheckpointView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CheckpointView copyWith({
    int? seq,
    String? prevHash,
    String? headHash,
    String? msgId,
    String? payload,
    String? signature,
    String? signerPublicKey,
    int? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CheckpointView',
      'seq': seq,
      'prevHash': prevHash,
      'headHash': headHash,
      'msgId': msgId,
      'payload': payload,
      'signature': signature,
      'signerPublicKey': signerPublicKey,
      'createdAt': createdAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CheckpointView',
      'seq': seq,
      'prevHash': prevHash,
      'headHash': headHash,
      'msgId': msgId,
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

class _CheckpointViewImpl extends CheckpointView {
  _CheckpointViewImpl({
    required int seq,
    required String prevHash,
    required String headHash,
    required String msgId,
    required String payload,
    required String signature,
    required String signerPublicKey,
    required int createdAt,
  }) : super._(
         seq: seq,
         prevHash: prevHash,
         headHash: headHash,
         msgId: msgId,
         payload: payload,
         signature: signature,
         signerPublicKey: signerPublicKey,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CheckpointView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CheckpointView copyWith({
    int? seq,
    String? prevHash,
    String? headHash,
    String? msgId,
    String? payload,
    String? signature,
    String? signerPublicKey,
    int? createdAt,
  }) {
    return CheckpointView(
      seq: seq ?? this.seq,
      prevHash: prevHash ?? this.prevHash,
      headHash: headHash ?? this.headHash,
      msgId: msgId ?? this.msgId,
      payload: payload ?? this.payload,
      signature: signature ?? this.signature,
      signerPublicKey: signerPublicKey ?? this.signerPublicKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
