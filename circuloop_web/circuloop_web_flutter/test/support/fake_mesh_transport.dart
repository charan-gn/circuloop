import 'dart:async';

import 'package:circuloop_web/mesh/mesh_models.dart';
import 'package:circuloop_web/mesh/mesh_transport.dart';

/// In-memory [MeshTransport] shared by mesh engine and market widget tests.
class FakeMeshTransport implements MeshTransport {
  FakeMeshTransport({
    required this.id,
    required this.medium,
    required this.speedRank,
    this.maxPayloadBytes = 4096,
    this.failSend = false,
    this.startGate,
    this.sendGate,
  }) : info = MeshTransportInfo(
         id: id,
         medium: medium,
         speedRank: speedRank,
         maxPayloadBytes: maxPayloadBytes,
         label: id,
       );

  final String id;
  final MeshMedium medium;
  final int speedRank;
  final int maxPayloadBytes;
  bool failSend;
  Completer<void>? startGate;
  Completer<void>? sendGate;

  @override
  final MeshTransportInfo info;

  final StreamController<MeshEnvelope> _incoming =
      StreamController<MeshEnvelope>.broadcast(sync: true);

  final List<MeshEnvelope> startedSends = <MeshEnvelope>[];
  final List<MeshEnvelope> sent = <MeshEnvelope>[];
  bool startCalled = false;
  bool started = false;
  bool stopped = false;

  @override
  Stream<MeshEnvelope> get incoming => _incoming.stream;

  @override
  bool get isAvailable => started;

  Future<void> completeStart() async {
    startGate?.complete();
    await Future<void>.delayed(Duration.zero);
  }

  void emit(MeshEnvelope envelope) => _incoming.add(envelope);

  @override
  Future<void> start() async {
    startCalled = true;
    final gate = startGate;
    if (gate != null) await gate.future;
    started = true;
  }

  @override
  Future<void> stop() async {
    started = false;
    stopped = true;
  }

  @override
  Future<int> send(MeshEnvelope envelope) async {
    startedSends.add(envelope);
    final gate = sendGate;
    if (gate != null) await gate.future;
    if (failSend) throw MeshTransportException('$id is down');
    sent.add(envelope);
    return 1;
  }

  Future<void> dispose() => _incoming.close();
}
