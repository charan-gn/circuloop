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
import 'package:serverpod/serverpod.dart' as _is;

abstract class RetryPendingFutureCallRetryOneModel
    implements _is.SerializableModel, _is.ProtocolSerialization {
  RetryPendingFutureCallRetryOneModel._({required this.msgId});

  factory RetryPendingFutureCallRetryOneModel({required String msgId}) =
      _RetryPendingFutureCallRetryOneModelImpl;

  factory RetryPendingFutureCallRetryOneModel.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RetryPendingFutureCallRetryOneModel(
      msgId: jsonSerialization['msgId'] as String,
    );
  }

  String msgId;

  /// Returns a shallow copy of this [RetryPendingFutureCallRetryOneModel]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RetryPendingFutureCallRetryOneModel copyWith({String? msgId});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RetryPendingFutureCallRetryOneModel',
      'msgId': msgId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _RetryPendingFutureCallRetryOneModelImpl
    extends RetryPendingFutureCallRetryOneModel {
  _RetryPendingFutureCallRetryOneModelImpl({required String msgId})
    : super._(msgId: msgId);

  /// Returns a shallow copy of this [RetryPendingFutureCallRetryOneModel]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RetryPendingFutureCallRetryOneModel copyWith({String? msgId}) {
    return RetryPendingFutureCallRetryOneModel(msgId: msgId ?? this.msgId);
  }
}
