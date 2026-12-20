import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import '../mesh_models.dart';
import '../mesh_transport.dart';
import 'lan_socket.dart';

/// LAN peer mesh over UDP multicast + broadcast.
///
/// This is the fastest local medium for phones/laptops on the same Wi-Fi: no
/// server round-trip, one datagram per envelope (split by the engine to fit
/// [maxPayloadBytes]). It works on Android/iOS/desktop and degrades to
/// unavailable on Flutter web, where [openLanMeshSocket] returns a stub.
class LanMeshTransport implements MeshTransport {
  LanMeshTransport({
    this.port = defaultPort,
    this.multicastGroup = defaultMulticastGroup,
    this.broadcast = true,
    this.socketFactory,
  });

  static const int defaultPort = 8101;
  static const String defaultMulticastGroup = '239.255.42.99';
  static const int maxEnvelopeBytes = 48 * 1024;

  final int port;
  final String multicastGroup;
  final bool broadcast;
  final LanMeshSocket Function()? socketFactory;

  final StreamController<MeshEnvelope> _incoming =
      StreamController<MeshEnvelope>.broadcast(sync: true);

  LanMeshSocket? _socket;
  StreamSubscription<List<int>>? _subscription;
  bool _started = false;
  bool _available = false;

  @override
  MeshTransportInfo get info => const MeshTransportInfo(
    id: 'lan',
    medium: MeshMedium.lan,
    speedRank: 100,
    maxPayloadBytes: maxEnvelopeBytes,
    label: 'LAN UDP multicast',
  );

  @override
  Stream<MeshEnvelope> get incoming => _incoming.stream;

  @override
  bool get isAvailable => _started && _available;

  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    final socket =
        socketFactory?.call() ??
        await openLanMeshSocket(
          port: port,
          multicastGroup: multicastGroup,
          broadcast: broadcast,
        );
    if (!socket.isSupported) {
      _available = false;
      return;
    }
    try {
      _subscription = socket.datagrams.listen(
        _onDatagram,
        onError: (Object _) {
          // Keep listening; a transient interface error should not tear down
          // the other mesh media.
        },
      );
      await socket.bind();
      _socket = socket;
      _available = true;
    } catch (_) {
      _available = false;
      _socket = null;
      await _subscription?.cancel();
      _subscription = null;
      try {
        await socket.close();
      } catch (_) {
        // Best effort cleanup for an unsupported/failed interface.
      }
    }
  }

  void _onDatagram(List<int> bytes) {
    if (bytes.isEmpty) return;
    try {
      final text = utf8.decode(bytes, allowMalformed: false);
      final envelope = MeshEnvelope.tryParse(text);
      if (envelope != null) _incoming.add(envelope);
    } catch (_) {
      // Ignore unrelated/corrupt datagrams on the shared multicast port.
    }
  }

  @override
  Future<int> send(MeshEnvelope envelope) async {
    final socket = _socket;
    if (!_available || socket == null) {
      throw MeshTransportException('LAN mesh transport is unavailable');
    }
    final bytes = Uint8List.fromList(utf8.encode(envelope.encode()));
    if (bytes.length > maxEnvelopeBytes) {
      throw MeshTransportException(
        'Envelope is ${bytes.length} bytes; LAN limit is $maxEnvelopeBytes',
      );
    }
    try {
      socket.send(bytes);
      return 1;
    } catch (error) {
      _available = false;
      throw MeshTransportException('LAN mesh send failed: $error', error);
    }
  }

  @override
  Future<void> stop() async {
    _started = false;
    _available = false;
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
    final socket = _socket;
    _socket = null;
    if (socket != null) {
      try {
        await socket.close();
      } catch (_) {
        // Already closed/failed.
      }
    }
  }

  Future<void> dispose() async {
    await stop();
    await _incoming.close();
  }
}
