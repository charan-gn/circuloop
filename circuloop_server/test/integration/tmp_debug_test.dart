import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:circuloop_server/src/services/ledger_query_service.dart';
import 'package:test/test.dart';

import '../support/test_support.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('debug notice stream', (session, endpoints) {
    final collector = actorFromSeed('collector', 1);
    final processor = actorFromSeed('processor', 33);
    final recycler = actorFromSeed('recycler', 65);
    setUp(() async {
      await registerActors(session, endpoints, [collector, processor, recycler]);
    });
    test('debug', () async {
      final actor = actorFromSeed('shop', 97);
      final view = await endpoints.actor.register(
        session,
        publicKeyHex: actor.publicKeyHex,
        role: 'shop',
        displayName: 'Corner shop',
      );
      print('registered ${view.actorId} role=${view.role}');
      final created = await submitAccepted(
        session,
        endpoints,
        LotCreateMessage(
          actorId: actor.actorId,
          lotId: IdGen().next(),
          grams: 500,
          materialCode: 1,
          grade: 2,
          contaminationBps: 0,
        ),
        actor,
      );
      print('created seq=${created.seq} notices=${created.notices}');
      final stream = endpoints.actor.watchNotices(
        session,
        actorId: actor.actorId,
      );
      final sw = Stopwatch()..start();
      final n = await stream.first.timeout(const Duration(seconds: 10));
      print('FIRST ${n.noticeId} ${n.type} ${n.seq} elapsed=${sw.elapsedMilliseconds}');
    });
  });
}
