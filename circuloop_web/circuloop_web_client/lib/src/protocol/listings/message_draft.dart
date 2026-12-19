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

abstract class MessageDraft
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MessageDraft._({
    this.messageId,
    required this.senderId,
    this.senderName,
    required this.body,
  });

  factory MessageDraft({
    String? messageId,
    required String senderId,
    String? senderName,
    required String body,
  }) = _MessageDraftImpl;

  factory MessageDraft.fromJson(Map<String, dynamic> jsonSerialization) {
    return MessageDraft(
      messageId: jsonSerialization['messageId'] as String?,
      senderId: jsonSerialization['senderId'] as String,
      senderName: jsonSerialization['senderName'] as String?,
      body: jsonSerialization['body'] as String,
    );
  }

  String? messageId;

  String senderId;

  String? senderName;

  String body;

  /// Returns a shallow copy of this [MessageDraft]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MessageDraft copyWith({
    String? messageId,
    String? senderId,
    String? senderName,
    String? body,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MessageDraft',
      if (messageId != null) 'messageId': messageId,
      'senderId': senderId,
      if (senderName != null) 'senderName': senderName,
      'body': body,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MessageDraft',
      if (messageId != null) 'messageId': messageId,
      'senderId': senderId,
      if (senderName != null) 'senderName': senderName,
      'body': body,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MessageDraftImpl extends MessageDraft {
  _MessageDraftImpl({
    String? messageId,
    required String senderId,
    String? senderName,
    required String body,
  }) : super._(
         messageId: messageId,
         senderId: senderId,
         senderName: senderName,
         body: body,
       );

  /// Returns a shallow copy of this [MessageDraft]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MessageDraft copyWith({
    Object? messageId = _Undefined,
    String? senderId,
    Object? senderName = _Undefined,
    String? body,
  }) {
    return MessageDraft(
      messageId: messageId is String? ? messageId : this.messageId,
      senderId: senderId ?? this.senderId,
      senderName: senderName is String? ? senderName : this.senderName,
      body: body ?? this.body,
    );
  }
}
