import 'dart:async';

import 'browser_channel_types.dart';

class _UnsupportedBrowserMeshChannel implements BrowserMeshChannel {
  @override
  bool get isSupported => false;

  @override
  Stream<String> get messages => const Stream<String>.empty();

  @override
  Future<void> open() async {}

  @override
  void post(String message) {
    throw UnsupportedError('BroadcastChannel is only available on Flutter web');
  }

  @override
  Future<void> close() async {}
}

Future<BrowserMeshChannel> openBrowserMeshChannel(String name) async {
  return _UnsupportedBrowserMeshChannel();
}
