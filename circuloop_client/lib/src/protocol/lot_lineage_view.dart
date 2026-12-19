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
import 'lot_event_view.dart' as _i6t42ptp;
import 'lot_view.dart' as _ikximyxz;

abstract class LotLineageView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LotLineageView._({
    required this.lotId,
    required this.rootLotId,
    required this.ancestors,
    required this.descendants,
    required this.lots,
    required this.events,
  });

  factory LotLineageView({
    required String lotId,
    required String rootLotId,
    required List<String> ancestors,
    required List<String> descendants,
    required List<_ikximyxz.LotView> lots,
    required List<_i6t42ptp.LotEventView> events,
  }) = _LotLineageViewImpl;

  factory LotLineageView.fromJson(Map<String, dynamic> jsonSerialization) {
    return LotLineageView(
      lotId: jsonSerialization['lotId'] as String,
      rootLotId: jsonSerialization['rootLotId'] as String,
      ancestors: _im76q030.Protocol().deserialize<List<String>>(
        jsonSerialization['ancestors'],
      ),
      descendants: _im76q030.Protocol().deserialize<List<String>>(
        jsonSerialization['descendants'],
      ),
      lots: _im76q030.Protocol().deserialize<List<_ikximyxz.LotView>>(
        jsonSerialization['lots'],
      ),
      events: _im76q030.Protocol().deserialize<List<_i6t42ptp.LotEventView>>(
        jsonSerialization['events'],
      ),
    );
  }

  String lotId;

  String rootLotId;

  List<String> ancestors;

  List<String> descendants;

  List<_ikximyxz.LotView> lots;

  List<_i6t42ptp.LotEventView> events;

  /// Returns a shallow copy of this [LotLineageView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LotLineageView copyWith({
    String? lotId,
    String? rootLotId,
    List<String>? ancestors,
    List<String>? descendants,
    List<_ikximyxz.LotView>? lots,
    List<_i6t42ptp.LotEventView>? events,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LotLineageView',
      'lotId': lotId,
      'rootLotId': rootLotId,
      'ancestors': ancestors.toJson(),
      'descendants': descendants.toJson(),
      'lots': lots.toJson(valueToJson: (v) => v.toJson()),
      'events': events.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LotLineageView',
      'lotId': lotId,
      'rootLotId': rootLotId,
      'ancestors': ancestors.toJson(),
      'descendants': descendants.toJson(),
      'lots': lots.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'events': events.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LotLineageViewImpl extends LotLineageView {
  _LotLineageViewImpl({
    required String lotId,
    required String rootLotId,
    required List<String> ancestors,
    required List<String> descendants,
    required List<_ikximyxz.LotView> lots,
    required List<_i6t42ptp.LotEventView> events,
  }) : super._(
         lotId: lotId,
         rootLotId: rootLotId,
         ancestors: ancestors,
         descendants: descendants,
         lots: lots,
         events: events,
       );

  /// Returns a shallow copy of this [LotLineageView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LotLineageView copyWith({
    String? lotId,
    String? rootLotId,
    List<String>? ancestors,
    List<String>? descendants,
    List<_ikximyxz.LotView>? lots,
    List<_i6t42ptp.LotEventView>? events,
  }) {
    return LotLineageView(
      lotId: lotId ?? this.lotId,
      rootLotId: rootLotId ?? this.rootLotId,
      ancestors: ancestors ?? this.ancestors.map((e0) => e0).toList(),
      descendants: descendants ?? this.descendants.map((e0) => e0).toList(),
      lots: lots ?? this.lots.map((e0) => e0.copyWith()).toList(),
      events: events ?? this.events.map((e0) => e0.copyWith()).toList(),
    );
  }
}
