import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import 'domain.dart';

/// Deterministic server-side P-256 signing key used to sign ledger receipts,
/// notices and checkpoints. The key is derived from the configured service
/// secret so every server instance sharing the secret verifies the same
/// signatures.
class LedgerSigning {
  static final Map<String, ({String privateKeyHex, String publicKeyHex})>
  _keys = {};

  static String _secret(Session session) {
    final env = Platform.environment['CIRCULOOP_SERVICE_SECRET'];
    if (env != null && env.trim().isNotEmpty) return env.trim();
    final configured = (session.passwords['serviceSecret'] ?? '').trim();
    if (configured.isNotEmpty) return configured;
    final fallback = (session.passwords['smsWebhookSecret'] ?? '').trim();
    if (fallback.isNotEmpty) return fallback;
    return 'circuloop-local-service-secret';
  }

  static ({String privateKeyHex, String publicKeyHex}) keyPair(
    Session session,
  ) {
    final secret = _secret(session);
    return _keys.putIfAbsent(secret, () {
      final seed = sha256Bytes(
        utf8.encode('circuloop-ledger-signing-v1:$secret'),
      );
      final generated = P256Crypto.generateKeyPair(seed: seed);
      return (
        privateKeyHex: generated.privateKeyHex,
        publicKeyHex: generated.publicKeyHex,
      );
    });
  }

  static String publicKeyHex(Session session) => keyPair(session).publicKeyHex;

  static String sign(Session session, String payload) {
    final keys = keyPair(session);
    final signature = P256Crypto.signBody(
      Uint8List.fromList(utf8.encode(payload)),
      keys.privateKeyHex,
    );
    return WireBytes.toHex(signature);
  }
}
