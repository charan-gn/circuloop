import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'browser_channel_types.dart';

class _WebBrowserMeshChannel implements BrowserMeshChannel {
  _WebBrowserMeshChannel(this.name);

  final String name;
  final StreamController<String> _messages =
      StreamController<String>.broadcast();
  web.BroadcastChannel? _channel;

  @override
  bool get isSupported => true;

  @override
  Stream<String> get messages => _messages.stream;

  @override
  Future<void> open() async {
    if (_channel != null) return;
    final channel = web.BroadcastChannel(name);
    channel.onmessage = ((web.Event event) {
      final data = (event as web.MessageEvent).data;
      if (data == null) return;
      final value = data.dartify();
      if (value is String) _messages.add(value);
    }).toJS;
    _channel = channel;
  }

  @override
  void post(String message) {
    final channel = _channel;
    if (channel == null) {
      throw StateError('BroadcastChannel is not open');
    }
    channel.postMessage(message.toJS);
  }

  @override
  Future<void> close() async {
    _channel?.close();
    _channel = null;
    await _messages.close();
  }
}

Future<BrowserMeshChannel> openBrowserMeshChannel(String name) async {
  return _WebBrowserMeshChannel(name);
}
