import 'dart:io';

import 'package:serverpod/serverpod.dart';

import 'sms_webhook_route.dart';
import 'web_security.dart';

SpaRoute buildStaticSpaRoute() {
  return SpaRoute(
    Directory('web/static'),
    fallback: File('web/static/index.html'),
  );
}

/// Registers static webapp hosting, SMS webhook and shared security middleware
/// on the Serverpod web server.
void configureWebServer(Serverpod pod) {
  final allowedOrigins =
      (pod.config.allowedOrigins ?? const <String>[]).toSet();
  final limiter = SlidingWindowRateLimiter();
  pod.webServer.addMiddleware(
    webSecurityMiddleware(
      allowedOrigins: allowedOrigins,
      rateLimiter: limiter,
    ),
    '/',
  );
  pod.webServer.addRoute(SmsWebhookRoute(), '/webhooks/sms');
  pod.webServer.addRoute(buildStaticSpaRoute(), '/');
}
