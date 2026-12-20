import 'dart:async';

/// Minimal UDP socket contract so the LAN transport is testable without real
/// network interfaces and compiles on Flutter web via the stub implementation.
abstract interface class LanMeshSocket {
  bool get isSupported;

  Stream<List<int>> get datagrams;

  Future<void> bind();

  void send(List<int> bytes);

  Future<void> close();
}
