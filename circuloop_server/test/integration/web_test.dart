import 'dart:convert';
import 'dart:io';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:circuloop_server/src/web/web_config.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:test/test.dart';

import '../support/test_support.dart';
import 'test_tools/serverpod_test_tools.dart';

Future<({int statusCode, String body})> _request(
  int port,
  String method,
  String path, {
  List<int>? body,
  Map<String, String> headers = const {},
}) async {
  final client = HttpClient();
  try {
    final request = await client.openUrl(
      method,
      Uri.parse('http://127.0.0.1:$port$path'),
    );
    request.followRedirects = false;
    headers.forEach((name, value) => request.headers.set(name, value));
    if (body != null) {
      request.contentLength = body.length;
      request.add(body);
    }
    final response = await request.close();
    final bytes = await response.fold<List<int>>(
      <int>[],
      (buffer, chunk) => buffer..addAll(chunk),
    );
    return (
      statusCode: response.statusCode,
      body: utf8.decode(bytes),
    );
  } finally {
    client.close(force: true);
  }
}

void main() {
  withServerpod(
    'Part B webhook authentication and static SPA hosting',
    (session, endpoints) {
      const webhookSecret = 'test-sms-webhook-secret';
      final collector = actorFromSeed('webhook-collector', 1);
      late int port;

      setUpAll(() async {
        final built = session.build();
        final pod = built.serverpod;
        configureWebServer(pod);
        await pod.webServer.start();
        port = pod.webServer.port!;
      });

      setUp(() async {
        await registerActors(session, endpoints, [collector]);
      });

      test('SMS webhook rejects bad auth and invalid payloads, accepts signed',
          () async {
        final ids = IdGen();
        final lotId = ids.next();
        final signed = SignedMessage.sign(
          LotCreateMessage(
            actorId: collector.actorId,
            lotId: lotId,
            grams: 1200,
            materialCode: 1,
            grade: 2,
            contaminationBps: 25,
          ),
          collector.privateKeyHex,
        );
        final jsonBody = utf8.encode(
          jsonEncode({'payload': base64Encode(signed.raw)}),
        );
        String signatureFor(List<int> bytes) => crypto.Hmac(
          crypto.sha256,
          utf8.encode(webhookSecret),
        ).convert(bytes).toString();

        // Missing signature header.
        final missing = await _request(
          port,
          'POST',
          '/webhooks/sms',
          body: jsonBody,
          headers: {'content-type': 'application/json'},
        );
        expect(missing.statusCode, 401);
        expect(missing.body, 'ERR unauthorized');

        // Invalid HMAC.
        final invalid = await _request(
          port,
          'POST',
          '/webhooks/sms',
          body: jsonBody,
          headers: {
            'content-type': 'application/json',
            'x-circuloop-signature': 'deadbeef',
          },
        );
        expect(invalid.statusCode, 401);
        expect(invalid.body, 'ERR unauthorized');

        // Valid HMAC over a malformed JSON payload.
        final malformedBody = utf8.encode('{"not_payload":true}');
        final malformed = await _request(
          port,
          'POST',
          '/webhooks/sms',
          body: malformedBody,
          headers: {
            'content-type': 'application/json',
            'x-circuloop-signature': signatureFor(malformedBody),
          },
        );
        expect(malformed.statusCode, 400);
        expect(malformed.body, 'ERR bad_payload');

        // Valid HMAC over bytes that are not a signed wire message.
        final badWireBody = utf8.encode(
          jsonEncode({'payload': base64Encode([1, 2, 3])}),
        );
        final badWire = await _request(
          port,
          'POST',
          '/webhooks/sms',
          body: badWireBody,
          headers: {
            'content-type': 'application/json',
            'x-circuloop-signature': signatureFor(badWireBody),
          },
        );
        expect(badWire.statusCode, 400);
        expect(badWire.body, startsWith('ERR '));

        // Body over the 4096 byte limit is rejected before processing.
        final oversizedBody = List<int>.filled(5000, 32);
        final oversized = await _request(
          port,
          'POST',
          '/webhooks/sms',
          body: oversizedBody,
          headers: {
            'content-type': 'application/json',
            'x-circuloop-signature': signatureFor(oversizedBody),
          },
        );
        expect(oversized.statusCode, 413);
        expect(oversized.body, 'ERR payload_too_large');

        // Valid signed message is forwarded to LedgerService.accept.
        final accepted = await _request(
          port,
          'POST',
          '/webhooks/sms',
          body: jsonBody,
          headers: {
            'content-type': 'application/json',
            'x-circuloop-signature': signatureFor(jsonBody),
          },
        );
        expect(accepted.statusCode, 200);
        expect(accepted.body, startsWith('OK LOT_CREATE '));

        final lot = await endpoints.market.lot(session, lotId: lotId);
        expect(lot, isNotNull);
        expect(lot!.ownerActorId, collector.actorId);
        expect(lot.grams, 1200);
        final receipt = await endpoints.ledger.getReceipt(
          session,
          msgId: signed.msgId,
        );
        expect(receipt, isNotNull);
        expect(receipt!.receipt, accepted.body);
        expect(receipt.status, 'ACCEPTED');

        // Replaying the same webhook is idempotent and returns the receipt.
        final replayed = await _request(
          port,
          'POST',
          '/webhooks/sms',
          body: jsonBody,
          headers: {
            'content-type': 'application/json',
            'x-circuloop-signature': 'sha256=${signatureFor(jsonBody)}',
          },
        );
        expect(replayed.statusCode, 200);
        expect(replayed.body, accepted.body);
      });

      test('static SPA route serves index.html for unknown client routes',
          () async {
        final indexFile = File('web/static/index.html');
        final expected = await indexFile.readAsString();
        expect(expected, contains('<h1>CircuLoop</h1>'));

        final root = await _request(port, 'GET', '/');
        expect(root.statusCode, 200);
        expect(root.body, expected);

        final clientRoute = await _request(
          port,
          'GET',
          '/listings/abc/order/42',
        );
        expect(clientRoute.statusCode, 200);
        expect(clientRoute.body, expected);
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
