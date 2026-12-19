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
import 'lot.dart' as _iy82bve1;
import 'lot_event.dart' as _i3s4om1g;

abstract class LineageView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LineageView._({
    required this.lotId,
    required this.ancestors,
    required this.descendants,
    required this.events,
  });

  factory LineageView({
    required String lotId,
    required List<_iy82bve1.Lot> ancestors,
    required List<_iy82bve1.Lot> descendants,
    required List<_i3s4om1g.LotEvent> events,
  }) = _LineageViewImpl;

  factory LineageView.fromJson(Map<String, dynamic> jsonSerialization) {
    return LineageView(
      lotId: jsonSerialization['lotId'] as String,
      ancestors: _im76q030.Protocol().deserialize<List<_iy82bve1.Lot>>(
        jsonSerialization['ancestors'],
      ),
      descendants: _im76q030.Protocol().deserialize<List<_iy82bve1.Lot>>(
        jsonSerialization['descendants'],
      ),
      events: _im76q030.Protocol().deserialize<List<_i3s4om1g.LotEvent>>(
        jsonSerialization['events'],
      ),
    );
  }

  String lotId;

  List<_iy82bve1.Lot> ancestors;

  List<_iy82bve1.Lot> descendants;

  List<_i3s4om1g.LotEvent> events;

  /// Returns a shallow copy of this [LineageView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LineageView copyWith({
    String? lotId,
    List<_iy82bve1.Lot>? ancestors,
    List<_iy82bve1.Lot>? descendants,
    List<_i3s4om1g.LotEvent>? events,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LineageView',
      'lotId': lotId,
      'ancestors': ancestors.toJson(valueToJson: (v) => v.toJson()),
      'descendants': descendants.toJson(valueToJson: (v) => v.toJson()),
      'events': events.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LineageView',
      'lotId': lotId,
      'ancestors': ancestors.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'descendants': descendants.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'events': events.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LineageViewImpl extends LineageView {
  _LineageViewImpl({
    required String lotId,
    required List<_iy82bve1.Lot> ancestors,
    required List<_iy82bve1.Lot> descendants,
    required List<_i3s4om1g.LotEvent> events,
  }) : super._(
         lotId: lotId,
         ancestors: ancestors,
         descendants: descendants,
         events: events,
       );

  /// Returns a shallow copy of this [LineageView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LineageView copyWith({
    String? lotId,
    List<_iy82bve1.Lot>? ancestors,
    List<_iy82bve1.Lot>? descendants,
    List<_i3s4om1g.LotEvent>? events,
  }) {
    return LineageView(
      lotId: lotId ?? this.lotId,
      ancestors:
          ancestors ?? this.ancestors.map((e0) => e0.copyWith()).toList(),
      descendants:
          descendants ?? this.descendants.map((e0) => e0.copyWith()).toList(),
      events: events ?? this.events.map((e0) => e0.copyWith()).toList(),
    );
  }
}
