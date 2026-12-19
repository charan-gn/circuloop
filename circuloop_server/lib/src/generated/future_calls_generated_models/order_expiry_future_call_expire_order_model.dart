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

abstract class OrderExpiryFutureCallExpireOrderModel
    implements _is.SerializableModel, _is.ProtocolSerialization {
  OrderExpiryFutureCallExpireOrderModel._({required this.orderId});

  factory OrderExpiryFutureCallExpireOrderModel({required String orderId}) =
      _OrderExpiryFutureCallExpireOrderModelImpl;

  factory OrderExpiryFutureCallExpireOrderModel.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return OrderExpiryFutureCallExpireOrderModel(
      orderId: jsonSerialization['orderId'] as String,
    );
  }

  String orderId;

  /// Returns a shallow copy of this [OrderExpiryFutureCallExpireOrderModel]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  OrderExpiryFutureCallExpireOrderModel copyWith({String? orderId});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OrderExpiryFutureCallExpireOrderModel',
      'orderId': orderId,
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

class _OrderExpiryFutureCallExpireOrderModelImpl
    extends OrderExpiryFutureCallExpireOrderModel {
  _OrderExpiryFutureCallExpireOrderModelImpl({required String orderId})
    : super._(orderId: orderId);

  /// Returns a shallow copy of this [OrderExpiryFutureCallExpireOrderModel]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  OrderExpiryFutureCallExpireOrderModel copyWith({String? orderId}) {
    return OrderExpiryFutureCallExpireOrderModel(
      orderId: orderId ?? this.orderId,
    );
  }
}
