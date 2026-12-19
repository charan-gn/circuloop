import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:serverpod/serverpod.dart';

import 'domain.dart';
import 'ledger_service.dart';

class WebhookResponse {
  const WebhookResponse(this.statusCode, this.body);

  final int statusCode;
  final String body;
}

class SmsWebhookService {
  static const int maxBodyBytes = 4096;

  static Future<WebhookResponse> handle(
    Session session, {
    required Uint8List bodyBytes,
    required String? contentType,
    required String? signatureHeader,
    required String? encodingHeader,
    required Map<String, String> queryParameters,
  }) async {
    if (bodyBytes.length > maxBodyBytes) {
      return const WebhookResponse(413, 'ERR payload_too_large');
    }
    final secret = _webhookSecret(session);
    if (secret == null) {
      return const WebhookResponse(500, 'ERR webhook_not_configured');
    }
    final providedSignature = _normalizeSignature(signatureHeader);
    if (providedSignature == null || providedSignature.isEmpty) {
      return const WebhookResponse(401, 'ERR unauthorized');
    }
    final expected = crypto.Hmac(
      crypto.sha256,
      utf8.encode(secret),
    ).convert(bodyBytes).toString();
    if (!constantTimeEquals(providedSignature, expected)) {
      return const WebhookResponse(401, 'ERR unauthorized');
    }

    String payloadText;
    String encoding = 'base64';
    try {
      final type = (contentType ?? '').toLowerCase();
      if (type.contains('application/json')) {
        final decoded = jsonDecode(utf8.decode(bodyBytes));
        if (decoded is! Map || decoded['payload'] is! String) {
          return const WebhookResponse(400, 'ERR bad_payload');
        }
        payloadText = decoded['payload'] as String;
        final rawEncoding = decoded['encoding'];
        if (rawEncoding != null) {
          if (rawEncoding is! String) {
            return const WebhookResponse(400, 'ERR bad_encoding');
          }
          encoding = rawEncoding;
        }
      } else if (type.contains('application/x-www-form-urlencoded')) {
        final fields = Uri.splitQueryString(utf8.decode(bodyBytes));
        final payload = fields['payload'];
        if (payload == null) {
          return const WebhookResponse(400, 'ERR bad_payload');
        }
        payloadText = payload;
        encoding = fields['encoding'] ?? 'base64';
      } else {
        payloadText = utf8.decode(bodyBytes).trim();
        encoding = queryParameters['encoding'] ?? encodingHeader ?? 'base64';
      }
    } on FormatException {
      return const WebhookResponse(400, 'ERR bad_payload');
    }

    final Uint8List messageBytes;
    try {
      messageBytes = _decodePayload(payloadText, encoding);
    } on FormatException {
      return const WebhookResponse(400, 'ERR bad_payload');
    }
    if (messageBytes.isEmpty) {
      return const WebhookResponse(400, 'ERR bad_payload');
    }

    try {
      SignedMessage.decode(messageBytes);
    } on CodecException catch (error) {
      return WebhookResponse(400, 'ERR ${error.code}');
    }

    final result = await LedgerService.accept(session, messageBytes);
    return WebhookResponse(200, result.receipt);
  }

  static String? _webhookSecret(Session session) {
    final env = Platform.environment['CIRCULOOP_SMS_WEBHOOK_SECRET'];
    final raw = (env != null && env.trim().isNotEmpty)
        ? env.trim()
        : (session.passwords['smsWebhookSecret'] ?? '').trim();
    if (raw.isEmpty) return null;
    return raw;
  }

  static String? _normalizeSignature(String? value) {
    if (value == null) return null;
    var trimmed = value.trim();
    final lower = trimmed.toLowerCase();
    if (lower.startsWith('sha256=')) {
      trimmed = trimmed.substring(7).trim();
    }
    return trimmed.toLowerCase();
  }

  static Uint8List _decodePayload(String payload, String encoding) {
    final normalizedEncoding = encoding.trim().toLowerCase();
    final cleaned = payload.trim();
    if (cleaned.isEmpty) {
      throw const FormatException('empty payload');
    }
    if (normalizedEncoding == 'hex') {
      if (cleaned.length.isOdd ||
          !RegExp(r'^[0-9a-fA-F]+$').hasMatch(cleaned)) {
        throw const FormatException('invalid hex payload');
      }
      return Uint8List.fromList([
        for (var i = 0; i < cleaned.length; i += 2)
          int.parse(cleaned.substring(i, i + 2), radix: 16),
      ]);
    }
    if (normalizedEncoding == 'base64' || normalizedEncoding == 'b64') {
      final padded = cleaned.padRight(
        cleaned.length + ((4 - cleaned.length % 4) % 4),
        '=',
      );
      try {
        return Uint8List.fromList(base64.decode(padded));
      } on FormatException {
        return Uint8List.fromList(base64Url.decode(padded));
      }
    }
    throw const FormatException('unsupported encoding');
  }
}
