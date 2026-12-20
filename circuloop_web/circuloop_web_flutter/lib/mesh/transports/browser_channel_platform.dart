import 'browser_channel_stub.dart'
    if (dart.library.js_interop) 'browser_channel_web.dart' as implementation;
import 'browser_channel_types.dart';

export 'browser_channel_types.dart';

Future<BrowserMeshChannel> openBrowserMeshChannel(String name) {
  return implementation.openBrowserMeshChannel(name);
}
