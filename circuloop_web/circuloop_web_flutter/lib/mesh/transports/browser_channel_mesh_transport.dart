import 'dart:async';
import 'dart:convert';

import '../mesh_models.dart';
import '../mesh_transport.dart';
import 'browser_channel_platform.dart';

/// Fast same-origin web medium using the browser BroadcastChannel API.
///
/// It is a no-op/unavailable on native platforms where [openBrowserMeshChannel]
/// returns the stub, while on Flutter web it gives tabs and PWA windows an
/// instant local link alongside Serverpod/Internet and LAN UDP.
class BrowserChannelMeshTransport implements MeshTransport {
  BrowserChannelMeshTransport({
    this.channelName = defaultChannelName,
    this.channelFactory,
  });

  static const String defaultChannelName = 'circuloop-mesh-v1';
  static const int maxEnvelopeBytes = 128 * 1024;

  final String channelName;
  final BrowserMeshChannel Function(String name)? channelFactory;

  final StreamController<MeshEnvelope> _incoming =
      StreamController<MeshEnvelope>.broadcast(sync: true);

  BrowserMeshChannel? _channel;
  StreamSubscription<String>? _subscription;
  bool _started = false;
  bool _available = false;

  @override
  MeshTransportInfo get info => const MeshTransportInfo(
    id: 'browser-channel',
    medium: MeshMedium.browserChannel,
    speedRank: 110,
    maxPayloadBytes: maxEnvelopeBytes,
    label: 'Browser BroadcastChannel',
  );

  @override
  Stream<MeshEnvelope> get incoming => _incoming.stream;

  @override
  bool get isAvailable => _started && _available;

  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    final channel =
        channelFactory?.call(channelName) ??
        await openBrowserMeshChannel(channelName);
    if (!channel.isSupported) {
      _available = false;
      return;
    }
    try {
      _subscription = channel.messages.listen(_onMessage);
      await channel.open();
      _channel = channel;
      _available = true;
    } catch (_) {
      _available = false;
      _channel = null;
      await _subscription?.cancel();
      _subscription = null;
      try {
        await channel.close();
      } catch (_) {
        // Best effort cleanup.
      }
    }
  }

  void _onMessage(String message) {
    final envelope = MeshEnvelope.tryParse(message);
    if (envelope != null) _incoming.add(envelope);
  }

  @override
  Future<int> send(MeshEnvelope envelope) async {
    final channel = _channel;
    if (!_available || channel == null) {
      throw MeshTransportException('Browser channel mesh transport is unavailable');
    }
    final encoded = envelope.encode();
    if (utf8.encode(encoded).length > maxEnvelopeBytes) {
      throw MeshTransportException('Envelope exceeds browser channel limit');
    }
    try {
      channel.post(encoded);
      return 1;
    } catch (error) {
      _available = false;
      throw MeshTransportException(
        'Browser channel mesh send failed: $error',
        error,
      );
    }
  }

  @override
  Future<void> stop() async {
    _started = false;
    _available = false;
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
    final channel = _channel;
    _channel = null;
    if (channel != null) {
      try {
        await channel.close();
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
