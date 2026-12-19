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
import 'package:circuloop_web_server/src/generated/protocol.dart' as _ipemn83y;
import 'package:serverpod/serverpod.dart' as _is;
import '../listings/chat_message_view.dart' as _i7m5hybg;

abstract class ChatThreadView
    implements _is.SerializableModel, _is.ProtocolSerialization {
  ChatThreadView._({
    required this.listingId,
    required this.messages,
  });

  factory ChatThreadView({
    required String listingId,
    required List<_i7m5hybg.ChatMessageView> messages,
  }) = _ChatThreadViewImpl;

  factory ChatThreadView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChatThreadView(
      listingId: jsonSerialization['listingId'] as String,
      messages: _ipemn83y.Protocol()
          .deserialize<List<_i7m5hybg.ChatMessageView>>(
            jsonSerialization['messages'],
          ),
    );
  }

  String listingId;

  List<_i7m5hybg.ChatMessageView> messages;

  /// Returns a shallow copy of this [ChatThreadView]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ChatThreadView copyWith({
    String? listingId,
    List<_i7m5hybg.ChatMessageView>? messages,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChatThreadView',
      'listingId': listingId,
      'messages': messages.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChatThreadView',
      'listingId': listingId,
      'messages': messages.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _ChatThreadViewImpl extends ChatThreadView {
  _ChatThreadViewImpl({
    required String listingId,
    required List<_i7m5hybg.ChatMessageView> messages,
  }) : super._(
         listingId: listingId,
         messages: messages,
       );

  /// Returns a shallow copy of this [ChatThreadView]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ChatThreadView copyWith({
    String? listingId,
    List<_i7m5hybg.ChatMessageView>? messages,
  }) {
    return ChatThreadView(
      listingId: listingId ?? this.listingId,
      messages: messages ?? this.messages.map((e0) => e0.copyWith()).toList(),
    );
  }
}
