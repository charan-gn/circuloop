import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'lan_socket_types.dart';

class _IoLanMeshSocket implements LanMeshSocket {
  _IoLanMeshSocket({
    required this.port,
    required this.multicastGroup,
    required this.broadcast,
  });

  final int port;
  final String multicastGroup;
  final bool broadcast;

  final StreamController<List<int>> _datagrams =
      StreamController<List<int>>.broadcast();
  RawDatagramSocket? _socket;

  @override
  bool get isSupported => true;

  @override
  Stream<List<int>> get datagrams => _datagrams.stream;

  @override
  Future<void> bind() async {
    if (_socket != null) return;
    final socket = await RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      port,
      reuseAddress: true,
    );
    socket.broadcastEnabled = broadcast;
    try {
      socket.joinMulticast(InternetAddress(multicastGroup));
    } catch (_) {
      // Some networks/interfaces do not support multicast; broadcast/unicast
      // send still works where the OS allows it.
    }
    socket.listen(
      (event) {
        if (event != RawSocketEvent.read) return;
        while (true) {
          final datagram = socket.receive();
          if (datagram == null) break;
          _datagrams.add(Uint8List.fromList(datagram.data));
        }
      },
      onError: (Object error) => _datagrams.addError(error),
      cancelOnError: false,
    );
    _socket = socket;
  }

  @override
  void send(List<int> bytes) {
    final socket = _socket;
    if (socket == null) {
      throw StateError('LAN mesh socket is not bound');
    }
    var sent = false;
    try {
      socket.send(
        bytes,
        InternetAddress(multicastGroup),
        port,
      );
      sent = true;
    } catch (_) {
      // Fall through to broadcast.
    }
    if (broadcast) {
      try {
        socket.send(bytes, InternetAddress('255.255.255.255'), port);
        sent = true;
      } catch (_) {
        // The multicast send may have succeeded.
      }
    }
    if (!sent) {
      throw StateError('Could not send LAN mesh datagram');
    }
  }

  @override
  Future<void> close() async {
    _socket?.close();
    _socket = null;
    await _datagrams.close();
  }
}

Future<LanMeshSocket> openLanMeshSocket({
  required int port,
  required String multicastGroup,
  bool broadcast = true,
}) async {
  return _IoLanMeshSocket(
    port: port,
    multicastGroup: multicastGroup,
    broadcast: broadcast,
  );
}
