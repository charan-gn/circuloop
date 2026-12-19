import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:circuloop_server/src/generated/protocol.dart';
import 'package:circuloop_server/src/ledger/ledger_crypto.dart'
    show LedgerKeys, computeEntryHash, kGenesisHash;
import 'package:circuloop_server/src/ledger/rate_limiter.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Real-commit concurrency tests. Rollback-wrapped test sessions share one
/// transaction and reject concurrent `transaction()` calls, so rollbacks are
/// disabled here and the tests build on each other's committed state.
void main() {
  withServerpod(
    'Given concurrent Part A submits against PostgreSQL',
    (sessionBuilder, endpoints) {
      setUp(RateLimiter.instance.reset);

      final ledgerKeys = LedgerKeys.fromPrivateKeyHex(
        '03a107bff3ce10be1d70dd18e74bc09967e4d6309ba50d5f1ddc8664125531b8',
      );

      test(
          '50 concurrent distinct creates receive gapless unique seqs and '
          'a consistent hash chain',
          () async {
        final alice = TestActor.fromSeed(300);
        await endpoints.actor
            .register(sessionBuilder, alice.pubkeyData, 'generator');

        // 50 in-flight sessions all racing to submit distinct messages from
        // the same actor (below both the 60/min actor and 300/min IP limits).
        final futures = <Future<Receipt>>[
          for (var i = 0; i < 50; i++)
            endpoints.ledger.submit(sessionBuilder, alice.lotCreate(weightG: 100 + i)),
        ];
        final receipts = await Future.wait(futures);

        final seqs = receipts.map((r) => r.seq).toList()..sort();
        expect(seqs, List.generate(50, (i) => i + 1));
        expect(receipts.map((r) => r.msgId).toSet().length, 50, reason: 'distinct msgIds');
        for (final receipt in receipts) {
          expect(receipt.status, kStatusAccepted);
          expect(receipt.reason, kReasonNone);
          expect(verify(ledgerKeys.pubkey, hexDecode(receipt.signedBytes)), isTrue);
        }

        final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 100);
        expect(page.headSeq, 50);
        expect(page.nextSeq, 50);
        expect(page.hasMore, isFalse);
        expect(page.entries.length, 50);
        expect(page.entries.map((e) => e.seq), List.generate(50, (i) => i + 1));
        expect(page.entries.map((e) => e.msgId).toSet().length, 50);
        expect(page.entries.every((e) => e.status == 'accepted'), isTrue);

        // The per-entry ledger hash chain recomputes from genesis and matches
        // the head8 carried by each receipt.
        final receiptByMsgId = {for (final r in receipts) r.msgId: r};
        var prev = kGenesisHash;
        for (final entry in page.entries) {
          final hash = computeEntryHash(
            prevHash: prev,
            msgIdBytes: hexDecode(entry.msgId),
            type: entry.type,
            seq: entry.seq,
          );
          expect(entry.ledgerHash, hexEncode(hash), reason: 'seq ${entry.seq}');
          final receipt = receiptByMsgId[entry.msgId]!;
          expect(receipt.seq, entry.seq);
          expect(receipt.head8, hexEncode(hash.sublist(0, 8)));
          prev = hash;
        }

        // Each lot was created exactly once.
        final held = await endpoints.lot.lotsHeldBy(sessionBuilder, alice.actorIdData);
        expect(held.length, 50);
        expect(held.map((l) => l.weightG).toSet().length, 50);
      }, timeout: const Timeout(Duration(minutes: 3)));

      test(
          'concurrent submits of the same message return one identical receipt '
          'and create a single ledger entry',
          () async {
        final bob = TestActor.fromSeed(301);
        await endpoints.actor.register(sessionBuilder, bob.pubkeyData, 'generator');

        final message = bob.lotCreate(weightG: 4242);
        final msgId = bob.lotCreateId(weightG: 4242);
        final receipts = await Future.wait(<Future<Receipt>>[
          for (var i = 0; i < 8; i++) endpoints.ledger.submit(sessionBuilder, message),
        ]);

        for (final receipt in receipts) {
          expect(receipt.status, kStatusAccepted);
          expect(receipt.reason, kReasonNone);
          expect(receipt.seq, 51);
          expect(receipt.msgId, hexEncode(msgId));
          expect(receipt.signedBytes, receipts.first.signedBytes);
        }
        expect(receipts.map((r) => r.id).toSet().length, 1);

        final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 100);
        expect(page.headSeq, 51);
        expect(page.entries.length, 51);
        expect(page.entries.where((e) => e.msgId == hexEncode(msgId)).length, 1);
        expect(page.entries.last.seq, 51);
        expect(page.entries.last.msgId, hexEncode(msgId));

        // Resubmitting after the race also returns the same stored receipt.
        final after = await endpoints.ledger.submit(sessionBuilder, message);
        expect(after.signedBytes, receipts.first.signedBytes);
        expect(after.seq, 51);
        expect((await endpoints.ledger.syncSince(sessionBuilder, 50, 10)).entries.length, 1);

        // Stored receipt lookup agrees.
        final stored = await endpoints.ledger.getReceipt(sessionBuilder, bd(msgId));
        expect(stored!.signedBytes, receipts.first.signedBytes);
        expect(stored.seq, 51);
      }, timeout: const Timeout(Duration(minutes: 2)));
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
