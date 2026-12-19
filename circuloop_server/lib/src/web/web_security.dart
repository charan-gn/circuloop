import 'package:serverpod/serverpod.dart';

class SlidingWindowRateLimiter {
  SlidingWindowRateLimiter({
    this.maxRequests = 60,
    this.window = const Duration(minutes: 1),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final int maxRequests;
  final Duration window;
  final DateTime Function() _now;
  final Map<String, List<DateTime>> _hits = {};

  bool allow(String key) {
    final current = _now().toUtc();
    final cutoff = current.subtract(window);
    final entries = _hits.putIfAbsent(key, () => <DateTime>[]);
    entries.removeWhere((timestamp) => !timestamp.isAfter(cutoff));
    if (entries.length >= maxRequests) return false;
    entries.add(current);
    return true;
  }

  void clear() => _hits.clear();
}

String? _firstHeader(Request request, String name) {
  final values = request.headers[name];
  if (values == null) return null;
  for (final value in values) {
    return value;
  }
  return null;
}

Response _withCors(
  Response response, {
  required String? origin,
  required bool originAllowed,
}) {
  if (!originAllowed || origin == null) return response;
  final headers = response.headers.transform((mh) {
    mh['Access-Control-Allow-Origin'] = [origin];
    mh['Vary'] = ['Origin'];
    mh['Access-Control-Allow-Methods'] = ['GET, POST, OPTIONS'];
    mh['Access-Control-Allow-Headers'] = [
      'Content-Type, X-Circuloop-Signature, X-Circuloop-Encoding',
    ];
    mh['Access-Control-Max-Age'] = ['600'];
  });
  return response.copyWith(headers: headers);
}

Middleware webSecurityMiddleware({
  required Set<String> allowedOrigins,
  required SlidingWindowRateLimiter rateLimiter,
}) {
  return (Handler next) => (Request request) async {
    final origin = _firstHeader(request, 'origin');
    final originAllowed = origin != null && allowedOrigins.contains(origin);
    final isWebhook = request.url.path == '/webhooks/sms';

    if (request.method == Method.options) {
      if (origin != null && !originAllowed) {
        return Response.forbidden(
          body: Body.fromString('Origin not allowed'),
        );
      }
      return _withCors(
        Response.noContent(),
        origin: origin,
        originAllowed: originAllowed,
      );
    }

    if (isWebhook && request.method == Method.post) {
      final remote = request.connectionInfo.remote.address.toString();
      if (!rateLimiter.allow(remote)) {
        return _withCors(
          Response(
            429,
            body: Body.fromString('ERR rate_limited', mimeType: MimeType.plainText),
          ),
          origin: origin,
          originAllowed: originAllowed,
        );
      }
    }

    final result = await next(request);
    if (result is Response) {
      return _withCors(
        result,
        origin: origin,
        originAllowed: originAllowed,
      );
    }
    return result;
  };
}
