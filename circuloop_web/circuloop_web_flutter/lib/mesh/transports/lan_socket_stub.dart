import 'dart:async';

import 'lan_socket_types.dart';

class _UnsupportedLanMeshSocket implements LanMeshSocket {
  @override
  bool get isSupported => false;

  @override
  Stream<List<int>> get datagrams => const Stream<List<int>>.empty();

  @override
  Future<void> bind() {
    return Future<void>.error(
      UnsupportedError('LAN UDP sockets are not available on this platform'),
    );
  }

  @override
  void send(List<int> bytes) {
    throw UnsupportedError('LAN UDP sockets are not available on this platform');
  }

  @override
  Future<void> close() async {}
}

Future<LanMeshSocket> openLanMeshSocket({
  required int port,
  required String multicastGroup,
  bool broadcast = true,
}) async {
  return _UnsupportedLanMeshSocket();
}
