import 'dart:io';

import 'src/generated/serverpod.dart';
import 'src/web/routes/app_config_route.dart';

/// The starting point of the Serverpod server.
///
/// Serverpod serves the Flutter web build from `web/app` at `/`, hands the app
/// its API URL through `/assets/assets/config.json`, and exposes listing/chat
/// endpoints that proxy to the Python CircuLoop ledger.
String? _publicApiUrl(Serverpod pod) {
  final environment = Platform.environment;
  final explicit = environment['CIRCULOOP_PUBLIC_API_URL']?.trim();
  if (explicit != null && explicit.isNotEmpty) {
    return explicit.replaceFirst(RegExp(r'/+$'), '');
  }

  final codespace = environment['CODESPACE_NAME']?.trim();
  final domain = environment['GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN']
      ?.trim();
  if (codespace != null &&
      codespace.isNotEmpty &&
      domain != null &&
      domain.isNotEmpty) {
    return 'https://$codespace-${pod.config.apiServer.port}.$domain';
  }
  return null;
}

void run(List<String> args) async {
  final pod = Serverpod(args);

  pod.webServer.addRoute(
    AppConfigRoute(
      apiConfig: pod.config.apiServer,
      publicApiUrl: _publicApiUrl(pod),
    ),
    '/assets/assets/config.json',
  );

  final appDir = Directory(Uri(path: 'web/app').toFilePath());
  if (appDir.existsSync()) {
    pod.webServer.addRoute(
      FlutterRoute(appDir, enableWasmHeaders: false),
      '/',
    );
  } else {
    final defaultRoute = StaticRoute.file(
      File(Uri(path: 'web/pages/build_flutter_app.html').toFilePath()),
    );

    pod.webServer.addMiddleware(
      FallbackMiddleware(
        fallback: defaultRoute,
        on: (response) => response.statusCode == 404,
      ).call,
      '/',
    );

    pod.webServer.addRoute(defaultRoute, '/**');
  }

  await pod.start();
}
