import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:circuloop_web/mesh/mesh_engine.dart';
import 'package:circuloop_web/mesh/mesh_models.dart';
import 'package:circuloop_web/mesh/mesh_transport.dart';

import 'support/fake_mesh_transport.dart';

MeshListing _listing(String id, {String note = 'pickup near market'}) {
  return MeshListing(
    listingId: id,
    lotId: 'lot-$id',
    material: 'ewaste',
    condition: 'reusable',
    weightKg: 12,
    note: note,
    ts: 1764000000000,
  );
}

MeshChat _chat(String id) {
  return MeshChat(
    messageId: id,
    listingId: 'listing-1',
    senderId: 'web-sender',
    senderName: 'Ravi',
    body: 'I can pick this up this evening.',
    ts: 1764000001000,
  );
}

void main() {
  test('starts all transports concurrently', () async {
    final gateA = Completer<void>();
    final gateB = Completer<void>();
    final a = FakeMeshTransport(
      id: 'cell',
      medium: MeshMedium.bluetooth,
      speedRank: 70,
      startGate: gateA,
    );
    final b = FakeMeshTransport(
      id: 'lan',
      medium: MeshMedium.lan,
      speedRank: 100,
      startGate: gateB,
    );
    final engine = MeshEngine(selfId: 'self', transports: [a, b]);

    final starting = engine.start();
    await Future<void>.delayed(Duration.zero);
    expect(a.startCalled, isTrue);
    expect(b.startCalled, isTrue);
    expect(engine.isStarted, isTrue);

    await a.completeStart();
    await b.completeStart();
    await starting;
    expect(a.started, isTrue);
    expect(b.started, isTrue);
    expect(engine.fastestTransport?.info.id, 'lan');
    await engine.dispose();
    await a.dispose();
    await b.dispose();
  });

  test(
    'adaptive returns fastest result and fans out to every active medium',
    () async {
      final slowGate = Completer<void>();
      final fast = FakeMeshTransport(
        id: 'lan',
        medium: MeshMedium.lan,
        speedRank: 100,
      );
      final slow = FakeMeshTransport(
        id: 'sms',
        medium: MeshMedium.sms,
        speedRank: 10,
        sendGate: slowGate,
      );
      final internet = FakeMeshTransport(
        id: 'serverpod',
        medium: MeshMedium.internet,
        speedRank: 60,
      );
      final engine = MeshEngine(
        selfId: 'self',
        transports: [slow, internet, fast],
      );
      await engine.start();

      final content = _chat('message-1');
      final report = await engine.sendContent([content]);
      expect(report.policy, MeshRoutePolicy.adaptive);
      expect(report.delivered, isTrue);
      expect(report.winnerTransportId, 'lan');
      expect(report.succeededTransportIds, contains('lan'));
      expect(fast.sent.single.contents.single.id, content.id);
      expect(slow.startedSends, hasLength(1));
      expect(slow.sent, isEmpty);

      slowGate.complete();
      await engine.settle();
      expect(slow.sent, hasLength(1));
      expect(internet.sent, hasLength(1));
      expect(slow.sent.single.envelopeId, fast.sent.single.envelopeId);

      final statuses = engine.statuses;
      expect(statuses.map((status) => status.transportId).toList(), [
        'lan',
        'serverpod',
        'sms',
      ]);
      expect(statuses.first.latencyMs, isNotNull);
      expect(statuses.first.successes, 1);

      await engine.dispose();
      await fast.dispose();
      await slow.dispose();
      await internet.dispose();
    },
  );

  test(
    'fastestOnly avoids other media and allMedia waits for every medium',
    () async {
      final fast = FakeMeshTransport(
        id: 'lan',
        medium: MeshMedium.lan,
        speedRank: 100,
      );
      final slow = FakeMeshTransport(
        id: 'sms',
        medium: MeshMedium.sms,
        speedRank: 10,
      );
      final engine = MeshEngine(selfId: 'self', transports: [slow, fast]);
      await engine.start();

      final first = await engine.sendContent(
        [_listing('listing-1')],
        policy: MeshRoutePolicy.fastestOnly,
      );
      await engine.settle();
      expect(first.winnerTransportId, 'lan');
      expect(fast.sent, hasLength(1));
      expect(slow.sent, isEmpty);

      final second = await engine.sendContent(
        [_listing('listing-2')],
        policy: MeshRoutePolicy.allMedia,
      );
      expect(second.succeededTransportIds, {'lan', 'sms'});
      expect(fast.sent, hasLength(2));
      expect(slow.sent, hasLength(1));

      await engine.dispose();
      await fast.dispose();
      await slow.dispose();
    },
  );

  test('fails over to the next medium when the fastest fails', () async {
    final fast = FakeMeshTransport(
      id: 'lan',
      medium: MeshMedium.lan,
      speedRank: 100,
      failSend: true,
    );
    final slow = FakeMeshTransport(
      id: 'serverpod',
      medium: MeshMedium.internet,
      speedRank: 60,
    );
    final engine = MeshEngine(selfId: 'self', transports: [fast, slow]);
    await engine.start();

    final report = await engine.sendContent([_listing('listing-1')]);
    expect(report.winnerTransportId, 'serverpod');
    expect(report.failures.keys, contains('lan'));
    expect(slow.sent, hasLength(1));

    final lanStatus = engine.statuses.firstWhere(
      (status) => status.transportId == 'lan',
    );
    expect(lanStatus.failures, 1);
    expect(lanStatus.consecutiveFailures, 1);
    expect(lanStatus.lastError, isA<MeshTransportException>());

    await engine.dispose();
    await fast.dispose();
    await slow.dispose();
  });

  test(
    'dedupes incoming envelopes/content and relays across other media',
    () async {
      final lan = FakeMeshTransport(
        id: 'lan',
        medium: MeshMedium.lan,
        speedRank: 100,
      );
      final sms = FakeMeshTransport(
        id: 'sms',
        medium: MeshMedium.sms,
        speedRank: 10,
      );
      final engine = MeshEngine(selfId: 'self', transports: [lan, sms]);
      await engine.start();

      final receivedContent = <MeshContent>[];
      final receivedEnvelopes = <MeshEnvelope>[];
      engine.incomingContent.listen(receivedContent.add);
      engine.incomingEnvelopes.listen(receivedEnvelopes.add);

      final listing = _listing('listing-1');
      final envelope = MeshEnvelope.content(
        senderId: 'peer',
        envelopeId: 'env-1',
        contents: [listing],
        ttl: 3,
        sentAt: 1764000000000,
      );
      lan.emit(envelope);
      await engine.settle();

      expect(receivedContent.map((item) => item.id).toList(), ['listing-1']);
      expect(receivedEnvelopes.single.envelopeId, 'env-1');
      expect(sms.sent, hasLength(1));
      expect(sms.sent.single.ttl, 2);
      expect(sms.sent.single.envelopeId, 'env-1');
      expect(lan.sent, isEmpty);

      // Same envelope id again is ignored.
      lan.emit(envelope);
      await engine.settle();
      expect(receivedEnvelopes, hasLength(1));
      expect(sms.sent, hasLength(1));

      // New envelope id but duplicate content item is ignored.
      final duplicateContent = MeshEnvelope.content(
        senderId: 'peer',
        envelopeId: 'env-2',
        contents: [listing],
        ttl: 3,
        sentAt: 1764000000001,
      );
      sms.emit(duplicateContent);
      await engine.settle();
      expect(receivedContent, hasLength(1));
      expect(receivedEnvelopes, hasLength(1));
      expect(lan.sent, isEmpty);

      // Envelopes claiming our own sender id are ignored (loop protection).
      lan.emit(
        MeshEnvelope.content(
          senderId: 'self',
          envelopeId: 'env-3',
          contents: [_listing('listing-2')],
        ),
      );
      await engine.settle();
      expect(receivedContent, hasLength(1));

      // Acknowledgements are deduped and relayed the same way.
      final ack = MeshEnvelope.ack(
        senderId: 'peer',
        envelopeId: 'ack-1',
        contentIds: ['listing-1'],
        ttl: 3,
        sentAt: 1764000000002,
      );
      lan.emit(ack);
      await engine.settle();
      expect(receivedEnvelopes, hasLength(2));
      expect(sms.sent, hasLength(2));
      expect(sms.sent.last.kind, MeshKind.ack);
      expect(sms.sent.last.ttl, 2);

      await engine.dispose();
      await lan.dispose();
      await sms.dispose();
    },
  );

  test('chunks envelopes to fit each transport payload limit', () async {
    final transport = FakeMeshTransport(
      id: 'lan',
      medium: MeshMedium.lan,
      speedRank: 100,
      maxPayloadBytes: 260,
    );
    final engine = MeshEngine(selfId: 'self', transports: [transport]);
    await engine.start();

    final contents = [
      _listing('listing-1', note: 'a' * 40),
      _listing('listing-2', note: 'b' * 40),
      _listing('listing-3', note: 'c' * 40),
      _listing('listing-4', note: 'd' * 40),
    ];
    final report = await engine.sendContent(
      contents,
      policy: MeshRoutePolicy.fastestOnly,
    );
    expect(report.delivered, isTrue);
    expect(transport.sent.length, greaterThan(1));
    for (final chunk in transport.sent) {
      expect(chunk.byteLength, lessThanOrEqualTo(260));
    }
    expect(
      transport.sent.map((env) => env.envelopeId).toSet().length,
      transport.sent.length,
    );
    final sentIds = {
      for (final envelope in transport.sent)
        for (final content in envelope.contents) content.id,
    };
    expect(sentIds, {'listing-1', 'listing-2', 'listing-3', 'listing-4'});

    await engine.dispose();
    await transport.dispose();
  });

  test('throws when no transport is available', () async {
    final transport = FakeMeshTransport(
      id: 'lan',
      medium: MeshMedium.lan,
      speedRank: 100,
    );
    final engine = MeshEngine(selfId: 'self', transports: [transport]);
    // Not started -> unavailable.
    await expectLater(
      engine.sendContent([_listing('listing-1')]),
      throwsA(isA<MeshTransportException>()),
    );
    await engine.dispose();
    await transport.dispose();
  });

  test('two engines bridge content across media links', () async {
    final aLan = FakeMeshTransport(
      id: 'lan',
      medium: MeshMedium.lan,
      speedRank: 100,
    );
    final aCloud = FakeMeshTransport(
      id: 'serverpod',
      medium: MeshMedium.internet,
      speedRank: 60,
    );
    final bLan = FakeMeshTransport(
      id: 'lan',
      medium: MeshMedium.lan,
      speedRank: 100,
    );
    final bCloud = FakeMeshTransport(
      id: 'serverpod',
      medium: MeshMedium.internet,
      speedRank: 60,
    );
    final a = MeshEngine(selfId: 'a', transports: [aLan, aCloud]);
    final b = MeshEngine(selfId: 'b', transports: [bLan, bCloud]);
    await a.start();
    await b.start();

    // A originates the content and sends it over both its LAN and cloud.
    final bReceived = <MeshContent>[];
    b.incomingContent.listen(bReceived.add);
    final content = _listing('listing-bridge');
    final aReport = await a.sendContent([content]);
    expect(aReport.delivered, isTrue);
    expect(aReport.winnerTransportId, 'lan');
    await a.settle();
    final aEnvelope = aLan.sent.single;
    expect(aCloud.sent, hasLength(1));
    expect(aCloud.sent.single.envelopeId, aEnvelope.envelopeId);

    // Simulate LAN delivery from A to B. B accepts the content and bridges it
    // onto its other medium (serverpod), not back to LAN.
    bLan.emit(aEnvelope);
    await b.settle();
    expect(bReceived.single.id, 'listing-bridge');
    expect(bCloud.sent, hasLength(1));
    expect(bCloud.sent.single.contents.single.id, 'listing-bridge');
    expect(bCloud.sent.single.ttl, aEnvelope.ttl - 1);
    expect(bLan.sent, isEmpty);

    // Duplicate delivery on B's cloud medium is ignored.
    aCloud.emit(aEnvelope);
    await b.settle();
    expect(bReceived, hasLength(1));
    expect(bCloud.sent, hasLength(1));

    await a.dispose();
    await b.dispose();
    await aLan.dispose();
    await aCloud.dispose();
    await bLan.dispose();
    await bCloud.dispose();
  });

  test('picks the best available route and pins sends to it', () async {
    final lan = FakeMeshTransport(
      id: 'lan',
      medium: MeshMedium.lan,
      speedRank: 100,
    );
    final cloud = FakeMeshTransport(
      id: 'serverpod',
      medium: MeshMedium.internet,
      speedRank: 80,
    );
    final engine = MeshEngine(selfId: 'self', transports: [lan, cloud]);
    await engine.start();

    final route = engine.pickBestAvailable();
    expect(route, isNotNull);
    expect(route!.transportId, 'lan');
    expect(engine.statuses.every((status) => status.available), isTrue);

    final first = await engine.sendContent(
      [_chat('message-1')],
      policy: MeshRoutePolicy.pinned,
      pinnedTransportId: route.transportId,
    );
    expect(first.policy, MeshRoutePolicy.pinned);
    expect(first.winnerTransportId, 'lan');
    expect(first.succeededTransportIds, {'lan'});
    expect(lan.sent, hasLength(1));
    expect(cloud.sent, isEmpty);

    // The chosen route is still the ranking winner.
    expect(engine.pickBestAvailable()!.transportId, 'lan');
    expect(engine.statuses.every((status) => status.available), isTrue);

    // Break the pinned route. Ranking now favors the cloud, but pinned sends
    // must neither rerank nor fall back.
    lan.failSend = true;
    await expectLater(
      engine.sendContent(
        [_chat('message-2')],
        policy: MeshRoutePolicy.pinned,
        pinnedTransportId: route.transportId,
      ),
      throwsA(isA<MeshTransportException>()),
    );
    expect(cloud.sent, isEmpty);
    expect(engine.pickBestAvailable()!.transportId, 'serverpod');
    expect(engine.statuses.every((status) => status.available), isTrue);

    // A non-pinned policy is free to use the new best route, proving the
    // ranking changed while the pinned selection did not.
    final fallback = await engine.sendContent(
      [_chat('message-3')],
      policy: MeshRoutePolicy.fastestOnly,
    );
    expect(fallback.winnerTransportId, 'serverpod');
    expect(cloud.sent, hasLength(1));

    await engine.dispose();
    await lan.dispose();
    await cloud.dispose();
  });

  test('pinned sends reject a transport that is not registered', () async {
    final lan = FakeMeshTransport(
      id: 'lan',
      medium: MeshMedium.lan,
      speedRank: 100,
    );
    final engine = MeshEngine(selfId: 'self', transports: [lan]);
    await engine.start();

    await expectLater(
      engine.sendContent(
        [_chat('message-1')],
        policy: MeshRoutePolicy.pinned,
        pinnedTransportId: 'missing',
      ),
      throwsA(isA<MeshTransportException>()),
    );
    expect(lan.sent, isEmpty);

    await engine.dispose();
    await lan.dispose();
  });
}
