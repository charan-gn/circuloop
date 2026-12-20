import 'mesh_models.dart';

/// Radio/network media the mesh can run over.
///
/// Every transport advertises the medium it uses and a base speed rank. The
/// engine keeps all available transports connected at once and learns their
/// real latency, so the fastest working link wins each send while the others
/// still receive copies for bridging and failover.
enum MeshMedium {
  lan,
  browserChannel,
  nearby,
  wifiDirect,
  bluetooth,
  internet,
  sms,
  custom,
}

/// Static metadata for a transport.
class MeshTransportInfo {
  const MeshTransportInfo({
    required this.id,
    required this.medium,
    required this.speedRank,
    required this.maxPayloadBytes,
    this.label = '',
  });

  /// Stable transport id, unique inside one [MeshEngine].
  final String id;

  final MeshMedium medium;

  /// Base speed preference; higher is faster. Measured latency adjusts this.
  final int speedRank;

  /// Largest envelope, in UTF-8 bytes, handed to [MeshTransport.send] at once.
  final int maxPayloadBytes;

  final String label;
}

/// Base class for transport failures.
class MeshTransportException implements Exception {
  MeshTransportException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'MeshTransportException: $message';
}

/// A media adapter that can send and receive [MeshEnvelope]s.
///
/// Transports are intentionally small and transport-agnostic: HTTP/Serverpod,
/// LAN UDP multicast, a browser BroadcastChannel, or a native bridge for
/// Nearby/Bluetooth/SMS all implement this same contract.
abstract interface class MeshTransport {
  MeshTransportInfo get info;

  /// Envelopes received from peers on this medium.
  Stream<MeshEnvelope> get incoming;

  /// True when this transport is started and its link is currently usable.
  bool get isAvailable;

  /// Starts listening/connecting. The engine calls this for every transport
  /// simultaneously rather than selecting one medium up front.
  Future<void> start();

  Future<void> stop();

  /// Hands [envelope] to the medium. Returns the number of peers/chunks sent.
  /// Throws [MeshTransportException] (or any error) when the medium fails.
  Future<int> send(MeshEnvelope envelope);
}

/// How the engine should use the active media for one envelope.
enum MeshRoutePolicy {
  /// Start the send on all active media concurrently, return as soon as the
  /// fastest one succeeds, and let the remaining copies finish in the
  /// background so every medium stays bridged. This is the default.
  adaptive,

  /// Use only the single fastest currently available transport, with no
  /// fan-out and no fallback.
  fastestOnly,

  /// Send on every active transport and wait for all of them to finish.
  allMedia,

  /// Send only on the one transport pinned by the caller (for example the
  /// route picked once when a chat was opened). The engine never reranks or
  /// falls back to another transport in this mode.
  pinned,
}

/// Outcome of [MeshEngine.sendEnvelope].
class MeshSendReport {
  const MeshSendReport({
    required this.envelopeId,
    required this.policy,
    required this.winnerTransportId,
    required this.succeededTransportIds,
    required this.sentCounts,
    required this.failures,
  });

  final String envelopeId;
  final MeshRoutePolicy policy;
  final String? winnerTransportId;
  final Set<String> succeededTransportIds;
  final Map<String, int> sentCounts;
  final Map<String, Object> failures;

  bool get delivered => succeededTransportIds.isNotEmpty;
}
