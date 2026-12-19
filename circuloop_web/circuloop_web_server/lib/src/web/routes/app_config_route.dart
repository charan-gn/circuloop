import 'package:serverpod/serverpod.dart';

class AppConfigWidget extends JsonWidget {
  final String apiUrl;

  AppConfigWidget({
    required this.apiUrl,
  }) : super(object: {'apiUrl': apiUrl});
}

/// Tells the Flutter web app where the Serverpod API lives.
///
/// Without an explicit [publicApiUrl], the API URL follows the host the
/// browser used to load the UI: `http://localhost:8082` gets
/// `http://localhost:8080`, and a phone opening `http://10.42.0.1:8082` on
/// the laptop hotspot gets `http://10.42.0.1:8080`.
class AppConfigRoute extends WidgetRoute {
  AppConfigRoute({
    required this.apiConfig,
    this.publicApiUrl,
  });

  final ServerConfig apiConfig;
  final String? publicApiUrl;

  @override
  Future<WebWidget> build(Session session, Request request) async {
    return AppConfigWidget(apiUrl: _resolveApiUrl(request));
  }

  String _resolveApiUrl(Request request) {
    final explicit = publicApiUrl?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      return explicit.replaceFirst(RegExp(r'/+$'), '');
    }
    final url = request.url;
    final host = url.hasAuthority && url.host.isNotEmpty
        ? url.host
        : apiConfig.publicHost;
    final authority = host.contains(':')
        ? '[$host]:${apiConfig.publicPort}'
        : '$host:${apiConfig.publicPort}';
    final scheme = url.scheme == 'https' ? 'https' : apiConfig.publicScheme;
    return '$scheme://$authority';
  }
}
