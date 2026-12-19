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

abstract class ChatMessageView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ChatMessageView._({
    required this.messageId,
    required this.listingId,
    required this.senderId,
    required this.senderName,
    required this.body,
    required this.ts,
    required this.createdAt,
  });

  factory ChatMessageView({
    required String messageId,
    required String listingId,
    required String senderId,
    required String senderName,
    required String body,
    required int ts,
    required int createdAt,
  }) = _ChatMessageViewImpl;

  factory ChatMessageView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChatMessageView(
      messageId: jsonSerialization['messageId'] as String,
      listingId: jsonSerialization['listingId'] as String,
      senderId: jsonSerialization['senderId'] as String,
      senderName: jsonSerialization['senderName'] as String,
      body: jsonSerialization['body'] as String,
      ts: jsonSerialization['ts'] as int,
      createdAt: jsonSerialization['createdAt'] as int,
    );
  }

  String messageId;

  String listingId;

  String senderId;

  String senderName;

  String body;

  int ts;

  int createdAt;

  /// Returns a shallow copy of this [ChatMessageView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChatMessageView copyWith({
    String? messageId,
    String? listingId,
    String? senderId,
    String? senderName,
    String? body,
    int? ts,
    int? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChatMessageView',
      'messageId': messageId,
      'listingId': listingId,
      'senderId': senderId,
      'senderName': senderName,
      'body': body,
      'ts': ts,
      'createdAt': createdAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChatMessageView',
      'messageId': messageId,
      'listingId': listingId,
      'senderId': senderId,
      'senderName': senderName,
      'body': body,
      'ts': ts,
      'createdAt': createdAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ChatMessageViewImpl extends ChatMessageView {
  _ChatMessageViewImpl({
    required String messageId,
    required String listingId,
    required String senderId,
    required String senderName,
    required String body,
    required int ts,
    required int createdAt,
  }) : super._(
         messageId: messageId,
         listingId: listingId,
         senderId: senderId,
         senderName: senderName,
         body: body,
         ts: ts,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ChatMessageView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChatMessageView copyWith({
    String? messageId,
    String? listingId,
    String? senderId,
    String? senderName,
    String? body,
    int? ts,
    int? createdAt,
  }) {
    return ChatMessageView(
      messageId: messageId ?? this.messageId,
      listingId: listingId ?? this.listingId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      body: body ?? this.body,
      ts: ts ?? this.ts,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
