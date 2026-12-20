import 'lan_socket_stub.dart'
    if (dart.library.io) 'lan_socket_io.dart' as implementation;
import 'lan_socket_types.dart';

export 'lan_socket_types.dart';

Future<LanMeshSocket> openLanMeshSocket({
  required int port,
  required String multicastGroup,
  bool broadcast = true,
}) {
  return implementation.openLanMeshSocket(
    port: port,
    multicastGroup: multicastGroup,
    broadcast: broadcast,
  );
}
