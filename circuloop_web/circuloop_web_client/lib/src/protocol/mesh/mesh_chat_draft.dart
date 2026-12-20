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

abstract class MeshChatDraft
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MeshChatDraft._({
    this.messageId,
    required this.listingId,
    this.senderId,
    this.senderName,
    required this.body,
    this.ts,
  });

  factory MeshChatDraft({
    String? messageId,
    required String listingId,
    String? senderId,
    String? senderName,
    required String body,
    int? ts,
  }) = _MeshChatDraftImpl;

  factory MeshChatDraft.fromJson(Map<String, dynamic> jsonSerialization) {
    return MeshChatDraft(
      messageId: jsonSerialization['messageId'] as String?,
      listingId: jsonSerialization['listingId'] as String,
      senderId: jsonSerialization['senderId'] as String?,
      senderName: jsonSerialization['senderName'] as String?,
      body: jsonSerialization['body'] as String,
      ts: jsonSerialization['ts'] as int?,
    );
  }

  String? messageId;

  String listingId;

  String? senderId;

  String? senderName;

  String body;

  int? ts;

  /// Returns a shallow copy of this [MeshChatDraft]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MeshChatDraft copyWith({
    String? messageId,
    String? listingId,
    String? senderId,
    String? senderName,
    String? body,
    int? ts,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MeshChatDraft',
      if (messageId != null) 'messageId': messageId,
      'listingId': listingId,
      if (senderId != null) 'senderId': senderId,
      if (senderName != null) 'senderName': senderName,
      'body': body,
      if (ts != null) 'ts': ts,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MeshChatDraft',
      if (messageId != null) 'messageId': messageId,
      'listingId': listingId,
      if (senderId != null) 'senderId': senderId,
      if (senderName != null) 'senderName': senderName,
      'body': body,
      if (ts != null) 'ts': ts,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MeshChatDraftImpl extends MeshChatDraft {
  _MeshChatDraftImpl({
    String? messageId,
    required String listingId,
    String? senderId,
    String? senderName,
    required String body,
    int? ts,
  }) : super._(
         messageId: messageId,
         listingId: listingId,
         senderId: senderId,
         senderName: senderName,
         body: body,
         ts: ts,
       );

  /// Returns a shallow copy of this [MeshChatDraft]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MeshChatDraft copyWith({
    Object? messageId = _Undefined,
    String? listingId,
    Object? senderId = _Undefined,
    Object? senderName = _Undefined,
    String? body,
    Object? ts = _Undefined,
  }) {
    return MeshChatDraft(
      messageId: messageId is String? ? messageId : this.messageId,
      listingId: listingId ?? this.listingId,
      senderId: senderId is String? ? senderId : this.senderId,
      senderName: senderName is String? ? senderName : this.senderName,
      body: body ?? this.body,
      ts: ts is int? ? ts : this.ts,
    );
  }
}
