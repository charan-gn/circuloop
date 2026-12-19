import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../services/sms_webhook_service.dart';

class SmsWebhookRoute extends Route {
  SmsWebhookRoute() : super(methods: {Method.post, Method.options});

  @override
  Future<Result> handleCall(Session session, Request request) async {
    if (request.method == Method.options) {
      return Response.noContent();
    }
    final contentLength = request.headers.contentLength;
    if (contentLength != null &&
        contentLength > SmsWebhookService.maxBodyBytes) {
      return _text(413, 'ERR payload_too_large');
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in request.read()) {
      if (builder.length + chunk.length > SmsWebhookService.maxBodyBytes) {
        return _text(413, 'ERR payload_too_large');
      }
      builder.add(chunk);
    }
    final response = await SmsWebhookService.handle(
      session,
      bodyBytes: builder.takeBytes(),
      contentType: _firstHeader(request, 'content-type'),
      signatureHeader: _firstHeader(request, 'x-circuloop-signature'),
      encodingHeader: _firstHeader(request, 'x-circuloop-encoding'),
      queryParameters: request.url.queryParameters,
    );
    return _text(response.statusCode, response.body);
  }

  static String? _firstHeader(Request request, String name) {
    final values = request.headers[name];
    if (values == null) return null;
    for (final value in values) {
      return value;
    }
    return null;
  }

  static Response _text(int statusCode, String body) {
    return Response(
      statusCode,
      body: Body.fromString(body, mimeType: MimeType.plainText),
    );
  }
}
