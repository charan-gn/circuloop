import 'dart:convert';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:circuloop_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import '../integration/test_tools/serverpod_test_tools.dart';

class TestActor {
  TestActor({
    required this.name,
    required this.privateKeyHex,
    required this.publicKeyHex,
    required this.actorId,
  });

  final String name;
  final String privateKeyHex;
  final String publicKeyHex;
  final String actorId;
}

TestActor actorFromSeed(String name, int start) {
  final seed = Uint8List.fromList(
    List<int>.generate(32, (i) => (start + i) & 0xff),
  );
  final keys = P256Crypto.generateKeyPair(seed: seed);
  return TestActor(
    name: name,
    privateKeyHex: keys.privateKeyHex,
    publicKeyHex: keys.publicKeyHex,
    actorId: P256Crypto.actorIdFromPublicKey(keys.publicKeyHex),
  );
}

class IdGen {
  int _next = 1;

  String next() => (_next++).toRadixString(16).padLeft(24, '0');
}

int nowSeconds() => DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;

Future<void> registerActors(
  TestSessionBuilder session,
  TestEndpoints endpoints,
  Iterable<TestActor> actors,
) async {
  for (final actor in actors) {
    final view = await endpoints.actor.registerActor(
      session,
      publicKeyHex: actor.publicKeyHex,
      displayName: actor.name,
    );
    expect(view.actorId, actor.actorId);
  }
}

Future<LedgerSubmitResult> submitMessage(
  TestSessionBuilder session,
  TestEndpoints endpoints,
  WireMessage message,
  TestActor actor,
) async {
  final signed = SignedMessage.sign(message, actor.privateKeyHex);
  return endpoints.ledger.submit(
    session,
    ByteData.sublistView(signed.raw),
  );
}

Future<LedgerSubmitResult> submitAccepted(
  TestSessionBuilder session,
  TestEndpoints endpoints,
  WireMessage message,
  TestActor actor,
) async {
  final result = await submitMessage(session, endpoints, message, actor);
  expect(
    result.accepted,
    isTrue,
    reason:
        'expected ${message.type.wireName} to be accepted, got '
        '${result.code}: ${result.detail}',
  );
  return result;
}

Future<LedgerSubmitResult> submitRejected(
  TestSessionBuilder session,
  TestEndpoints endpoints,
  WireMessage message,
  TestActor actor, {
  String? code,
}) async {
  final result = await submitMessage(session, endpoints, message, actor);
  expect(
    result.accepted,
    isFalse,
    reason: 'expected ${message.type.wireName} to be rejected',
  );
  if (code != null) {
    expect(result.code, code);
  }
  expect(result.receipt, 'ERR ${result.code}');
  return result;
}

Future<LotView> createLot(
  TestSessionBuilder session,
  TestEndpoints endpoints,
  TestActor actor, {
  required String lotId,
  int grams = 10000,
  int materialCode = 1,
  int grade = 2,
  int contaminationBps = 50,
}) async {
  await submitAccepted(
    session,
    endpoints,
    LotCreateMessage(
      actorId: actor.actorId,
      lotId: lotId,
      grams: grams,
      materialCode: materialCode,
      grade: grade,
      contaminationBps: contaminationBps,
    ),
    actor,
  );
  final lot = await endpoints.market.lot(session, lotId: lotId);
  return lot!;
}

Future<LotView> createProcessedLot(
  TestSessionBuilder session,
  TestEndpoints endpoints,
  TestActor actor, {
  required String lotId,
  required String processedLotId,
  int grams = 10000,
  int materialCode = 1,
  int grade = 2,
  int contaminationBps = 50,
  int yieldBps = 8000,
}) async {
  await createLot(
    session,
    endpoints,
    actor,
    lotId: lotId,
    grams: grams,
    materialCode: materialCode,
    grade: grade,
    contaminationBps: contaminationBps,
  );
  final outputGrams = grams * yieldBps ~/ 10000;
  await submitAccepted(
    session,
    endpoints,
    LotProcessMessage(
      actorId: actor.actorId,
      inputLotId: lotId,
      outputLotId: processedLotId,
      inputGrams: grams,
      outputGrams: outputGrams,
      yieldBps: yieldBps,
    ),
    actor,
  );
  return (await endpoints.market.lot(session, lotId: processedLotId))!;
}

Future<void> createListing(
  TestSessionBuilder session,
  TestEndpoints endpoints,
  TestActor actor, {
  required String listingId,
  required String lotId,
  required int quantityGrams,
  required int pricePerKgPaise,
  required int expiresAt,
}) async {
  await submitAccepted(
    session,
    endpoints,
    ListingMessage(
      actorId: actor.actorId,
      listingId: listingId,
      lotId: lotId,
      quantityGrams: quantityGrams,
      pricePerKgPaise: pricePerKgPaise,
      expiresAt: expiresAt,
    ),
    actor,
  );
}

Future<void> placeOrder(
  TestSessionBuilder session,
  TestEndpoints endpoints,
  TestActor buyer, {
  required String orderId,
  required String listingId,
  required int quantityGrams,
  required int maxPricePerKgPaise,
  required int expiresAt,
}) async {
  await submitAccepted(
    session,
    endpoints,
    OrderMessage(
      actorId: buyer.actorId,
      orderId: orderId,
      listingId: listingId,
      quantityGrams: quantityGrams,
      maxPricePerKgPaise: maxPricePerKgPaise,
      expiresAt: expiresAt,
    ),
    buyer,
  );
}

Future<void> handoverLot(
  TestSessionBuilder session,
  TestEndpoints endpoints,
  TestActor from, {
  required String lotId,
  required TestActor to,
  required int grams,
}) async {
  await submitAccepted(
    session,
    endpoints,
    LotHandoverMessage(
      actorId: from.actorId,
      lotId: lotId,
      toActorId: to.actorId,
      grams: grams,
    ),
    from,
  );
}

Future<LedgerSubmitResult> receiveLot(
  TestSessionBuilder session,
  TestEndpoints endpoints,
  TestActor to, {
  required String lotId,
  required TestActor from,
  required int grams,
  String? orderId,
}) {
  return submitMessage(
    session,
    endpoints,
    LotReceiveMessage(
      actorId: to.actorId,
      lotId: lotId,
      fromActorId: from.actorId,
      grams: grams,
      orderId: orderId,
    ),
    to,
  );
}

String sha256Prefix32(String value) {
  final bytes = crypto.sha256.convert(utf8.encode(value)).bytes;
  return bytes
      .sublist(0, 16)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
}
