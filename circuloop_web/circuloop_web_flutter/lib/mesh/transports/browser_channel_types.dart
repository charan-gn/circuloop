import 'dart:async';

/// Browser BroadcastChannel contract. Same-origin tabs/devices share this
/// ultra-low-latency local medium on Flutter web.
abstract interface class BrowserMeshChannel {
  bool get isSupported;

  Stream<String> get messages;

  Future<void> open();

  void post(String message);

  Future<void> close();
}
