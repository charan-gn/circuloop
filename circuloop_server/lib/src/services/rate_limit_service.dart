import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../web/web_security.dart';

/// Basic per-IP + gateway rate limiting for API endpoint calls.
///
/// Test and internal sessions without an HTTP request are never limited so
/// integration tests can exercise bursts of concurrent submissions.
class ApiRateLimiter {
  static final SlidingWindowRateLimiter _limiter = SlidingWindowRateLimiter(
    maxRequests: _configuredMaxRequests(),
    window: const Duration(minutes: 1),
  );

  static int _configuredMaxRequests() {
    final raw = Platform.environment['CIRCULOOP_API_RATE_LIMIT'];
    final parsed = raw == null ? null : int.tryParse(raw.trim());
    if (parsed != null && parsed > 0) return parsed;
    return 300;
  }

  static String? _firstHeader(Request request, String name) {
    final values = request.headers[name];
    if (values == null || values.isEmpty) return null;
    for (final value in values) {
      return value;
    }
    return null;
  }

  static String keyFor(Request request) {
    final forwarded = _firstHeader(request, 'forwarded');
    final xForwardedFor = _firstHeader(request, 'x-forwarded-for');
    String ip;
    if (forwarded != null && forwarded.trim().isNotEmpty) {
      ip = forwarded.split(',').first.trim();
    } else if (xForwardedFor != null && xForwardedFor.trim().isNotEmpty) {
      ip = xForwardedFor.split(',').first.trim();
    } else {
      ip = request.connectionInfo.remote.address.toString();
    }
    final gateway = _firstHeader(request, 'x-circuloop-gateway')?.trim() ?? '';
    return '$ip|$gateway';
  }

  static bool allow(Session session) {
    final request = session.request;
    if (request == null) return true;
    return _limiter.allow(keyFor(request));
  }

  static void reset() => _limiter.clear();
}
