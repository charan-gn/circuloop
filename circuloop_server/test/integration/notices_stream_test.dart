import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:circuloop_server/src/generated/protocol.dart';
import 'package:circuloop_server/src/ledger/ledger_crypto.dart'
    show LedgerKeys;
import 'package:circuloop_server/src/ledger/rate_limiter.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

/// `watchNotices` polls PostgreSQL while subscribed. The rollback test proxy
/// only allows one database operation at a time on its shared transaction, so
/// stream tests run with real commits (`RollbackDatabase.disabled`), which is
/// also how the endpoint behaves in production.
void main() {
  withServerpod(
    'Given the Part A notice stream',
    (sessionBuilder, endpoints) {
      setUp(RateLimiter.instance.reset);

      final ledgerKeys = LedgerKeys.fromPrivateKeyHex(
        '03a107bff3ce10be1d70dd18e74bc09967e4d6309ba50d5f1ddc8664125531b8',
      );

      Future<TestActor> register(TestActor actor, String role) async {
        await endpoints.actor.register(sessionBuilder, actor.pubkeyData, role);
        return actor;
      }

      Future<Receipt> submit(ByteData message) =>
          endpoints.ledger.submit(sessionBuilder, message);

      test('watchNotices streams signed notices only to the recipient',
          () async {
        final alice = await register(TestActor.fromSeed(9), 'generator');
        final bob = await register(TestActor.fromSeed(10), 'collector');

        final lotId = alice.lotCreateId(weightG: 1000);
        expect((await submit(alice.lotCreate(weightG: 1000))).seq, 1);
        expect((await submit(alice.handover(lotId, bob.actorId))).seq, 2);
        expect((await submit(bob.receive(lotId))).seq, 3);

        final bobNotices = await endpoints.actor
            .watchNotices(sessionBuilder, bob.actorIdData)
            .take(1)
            .timeout(const Duration(seconds: 10))
            .toList();
        expect(bobNotices.length, 1);
        final handoverNotice = bobNotices.single;
        expect(handoverNotice.kind, kNoticeLotHandover);
        expect(handoverNotice.toActorId, hexEncode(bob.actorId));
        expect(handoverNotice.fromActorId, hexEncode(ledgerKeys.actorId));
        expect(handoverNotice.seq, 2);
        expect(handoverNotice.qtyG, 1000);
        expect(handoverNotice.refId, hexEncode(lotId));
        expect(handoverNotice.detail, 0);

        final noticeBytes = hexDecode(handoverNotice.signedBytes);
        expect(verify(ledgerKeys.pubkey, noticeBytes), isTrue);
        final noticeFrame = decode(noticeBytes);
        expect(noticeFrame.type, kTypeNotice);
        expect(noticeFrame.ledgerSigned, isTrue);
        expect(noticeFrame.fromId, ledgerKeys.actorId);
        expect(noticeFrame.toId, bob.actorId);
        final noticeBodyMap = decodeBody(kTypeNotice, noticeFrame.body);
        expect(noticeBodyMap['kind'], kNoticeLotHandover);
        expect(noticeBodyMap['seq'], 2);
        expect(noticeBodyMap['qtyG'], 1000);
        expect(hexEncode(noticeBodyMap['refId'] as List<int>), hexEncode(lotId));

        final aliceNotices = await endpoints.actor
            .watchNotices(sessionBuilder, alice.actorIdData)
            .take(2)
            .timeout(const Duration(seconds: 10))
            .toList();
        expect(aliceNotices.map((n) => n.kind),
            [kNoticeLotCreated, kNoticeLotReceived]);
        expect(aliceNotices.map((n) => n.seq), [1, 3]);
        expect(aliceNotices.every((n) => n.toActorId == hexEncode(alice.actorId)),
            isTrue);
        for (final notice in aliceNotices) {
          expect(verify(ledgerKeys.pubkey, hexDecode(notice.signedBytes)), isTrue);
        }
      }, timeout: const Timeout(Duration(minutes: 2)));

      test('pending and expired messages notify sender with PENDING then '
          'REJECTED', () async {
        final alice = await register(TestActor.fromSeed(12), 'generator');
        final bob = await register(TestActor.fromSeed(13), 'collector');

        final lotId = alice.lotCreateId(weightG: 1000);
        await submit(alice.lotCreate(weightG: 1000));

        final receiveMsgId = bob.idOf(
          type: kTypeLotReceive,
          ts: 1795000200,
          body: lotReceiveBody(lotId),
        );
        final pending = await submit(bob.receive(lotId));
        expect(pending.status, kStatusPending);
        final pendingSeq = pending.seq;

        for (var i = 0; i < kMaxPendingRetries; i++) {
          await endpoints.futureCalls.retryPending
              .retryOne(sessionBuilder, hexEncode(receiveMsgId));
        }
        final expired =
            await endpoints.ledger.getReceipt(sessionBuilder, bd(receiveMsgId));
        expect(expired!.status, kStatusRejected);
        expect(expired.reason, kReasonDependencyMissing);

        final notices = await endpoints.actor
            .watchNotices(sessionBuilder, bob.actorIdData)
            .take(2)
            .timeout(const Duration(seconds: 10))
            .toList();
        expect(notices.map((n) => n.kind), [kNoticePending, kNoticeRejected]);
        expect(notices.map((n) => n.seq), [pendingSeq, pendingSeq]);
        expect(notices.map((n) => n.detail),
            [kReasonDependencyMissing, kReasonDependencyMissing]);
        for (final notice in notices) {
          expect(notice.refId, hexEncode(receiveMsgId));
          expect(notice.qtyG, 0);
          expect(notice.toActorId, hexEncode(bob.actorId));
          expect(notice.fromActorId, hexEncode(ledgerKeys.actorId));
          expect(verify(ledgerKeys.pubkey, hexDecode(notice.signedBytes)), isTrue);
        }
        // The rejected notice carries the REJECTED sequence payload.
        final rejectedBody = decodeBody(
          kTypeNotice,
          decode(hexDecode(notices.last.signedBytes)).body,
        );
        expect(rejectedBody['kind'], kNoticeRejected);
        expect(rejectedBody['seq'], pendingSeq);
        expect(rejectedBody['detail'], kReasonDependencyMissing);
        expect(hexEncode(rejectedBody['refId'] as List<int>),
            hexEncode(receiveMsgId));
      }, timeout: const Timeout(Duration(minutes: 2)));
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
