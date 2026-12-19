import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:circuloop_server/src/generated/protocol.dart';
import 'package:circuloop_server/src/ledger/ledger_crypto.dart'
    show LedgerKeys, computeEntryHash, computeMerkleRoot, kGenesisHash;
import 'package:circuloop_server/src/ledger/rate_limiter.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the Part A ledger protocol and auth', (
    sessionBuilder,
    endpoints,
  ) {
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

    void expectSignedReceipt(
      Receipt receipt,
      LedgerKeys keys, {
      required List<int> msgId,
      required int status,
      required int reason,
      required List<int> fromId,
    }) {
      final bytes = hexDecode(receipt.signedBytes);
      expect(verify(keys.pubkey, bytes), isTrue);
      final frame = decode(bytes);
      expect(frame.type, kTypeReceipt);
      expect(frame.ledgerSigned, isTrue);
      expect(frame.flags & kFlagReserved, 0);
      expect(frame.fromId, keys.actorId);
      expect(frame.toId, fromId);
      final body = decodeBody(kTypeReceipt, frame.body);
      expect(hexEncode(body['msgId'] as List<int>), hexEncode(msgId));
      expect(body['status'], status);
      expect(body['reason'], reason);
      expect(body['seq'], receipt.seq);
      expect(hexEncode(body['head8'] as List<int>), receipt.head8);
    }

    test('register validates inputs, is idempotent and rejects role changes',
        () async {
      final alice = TestActor.fromSeed(1);

      final actor = await endpoints.actor
          .register(sessionBuilder, alice.pubkeyData, 'generator');
      expect(actor.actorId, hexEncode(alice.actorId));
      expect(actor.pubkey, hexEncode(alice.pubkey));
      expect(actor.role, 'generator');
      expect(actor.status, 'active');

      // The generated client model field is `id`; registering again returns
      // the same row.
      final again = await endpoints.actor
          .register(sessionBuilder, alice.pubkeyData, 'generator');
      expect(again.id, actor.id);
      expect(again.actorId, actor.actorId);

      await expectLater(
        endpoints.actor.register(sessionBuilder, alice.pubkeyData, 'collector'),
        throwsA(isA<LedgerException>()
            .having((e) => e.code, 'code', 'actor_exists')),
      );
      await expectLater(
        endpoints.actor.register(sessionBuilder, alice.pubkeyData, 'wizard'),
        throwsA(isA<LedgerException>()
            .having((e) => e.code, 'code', 'invalid_role')),
      );
      await expectLater(
        endpoints.actor
            .register(sessionBuilder, bd(List<int>.filled(33, 0)), 'generator'),
        throwsA(isA<LedgerException>()
            .having((e) => e.code, 'code', 'invalid_pubkey')),
      );
      await expectLater(
        endpoints.actor.register(sessionBuilder, bd(List<int>.filled(32, 1)),
            'generator'),
        throwsA(isA<LedgerException>()
            .having((e) => e.code, 'code', 'invalid_pubkey')),
      );
    });

    test('structural rejects are signed, unsequenced and not persisted',
        () async {
      final alice = await register(TestActor.fromSeed(2), 'generator');
      final stranger = TestActor.fromSeed(3);
      final genesisHead8 = hexEncode(kGenesisHash.sublist(0, 8));

      // --- bad signature: flip one bit in the 64-byte signature suffix.
      final good = alice.lotCreate(weightG: 1000);
      final goodBytes = List<int>.from(good.buffer.asUint8List(
        good.offsetInBytes,
        good.lengthInBytes,
      ));
      final createId = alice.lotCreateId(weightG: 1000);
      final tampered = List<int>.of(goodBytes);
      tampered[tampered.length - 1] ^= 0x01;
      final badSig = await submit(bd(tampered));
      expect(badSig.status, kStatusRejected);
      expect(badSig.reason, kReasonBadSignature);
      expect(badSig.seq, 0);
      expect(badSig.type, kTypeLotCreate);
      expect(badSig.actorId, hexEncode(alice.actorId));
      expect(badSig.msgId, hexEncode(createId));
      expect(badSig.head8, genesisHead8);
      expectSignedReceipt(
        badSig,
        ledgerKeys,
        msgId: createId,
        status: kStatusRejected,
        reason: kReasonBadSignature,
        fromId: alice.actorId,
      );
      expect(await endpoints.ledger.getReceipt(sessionBuilder, bd(createId)),
          isNull);

      // --- unknown actor.
      final unknown = await submit(stranger.lotCreate(weightG: 500));
      expect(unknown.status, kStatusRejected);
      expect(unknown.reason, kReasonUnknownActor);
      expect(unknown.seq, 0);
      expect(unknown.actorId, hexEncode(stranger.actorId));

      // --- forged ledger-signed type (NOTICE) from a registered client.
      final forgedNotice = alice.signed(
        type: kTypeNotice,
        toId: alice.actorId,
        body: noticeBody(
          kind: kNoticeLotCreated,
          refId: createId,
          seq: 1,
          qtyG: 1000,
          detail: 0,
        ),
      );
      final forgedNoticeReceipt = await submit(ByteData.sublistView(forgedNotice));
      expect(forgedNoticeReceipt.status, kStatusRejected);
      expect(forgedNoticeReceipt.reason, kReasonNotAuthorized);
      expect(forgedNoticeReceipt.seq, 0);

      // --- client lot type carrying the ledgerSigned flag.
      final flagged = alice.signed(
        type: kTypeLotCreate,
        flags: kFlagLedgerSigned,
        body: lotCreateBody(
          material: 0,
          condition: 0,
          grade: 1,
          contaminationBps: 250,
          weightG: 1000,
        ),
      );
      final flaggedReceipt = await submit(ByteData.sublistView(flagged));
      expect(flaggedReceipt.status, kStatusRejected);
      expect(flaggedReceipt.reason, kReasonNotAuthorized);
      expect(flaggedReceipt.seq, 0);

      // --- unsigned frame.
      final unsigned = alice.unsigned(
        type: kTypeLotCreate,
        body: lotCreateBody(
          material: 0,
          condition: 0,
          grade: 1,
          contaminationBps: 250,
          weightG: 1000,
        ),
      );
      final unsignedReceipt = await submit(ByteData.sublistView(unsigned));
      expect(unsignedReceipt.status, kStatusRejected);
      expect(unsignedReceipt.reason, kReasonBadFormat);
      expect(unsignedReceipt.seq, 0);
      expect(unsignedReceipt.msgId, hexEncode(alice.lotCreateId(weightG: 1000)));

      // --- valid signature but malformed type-specific body.
      final badBody = alice.signed(type: kTypeLotCreate, body: [1, 2, 3]);
      final badBodyReceipt = await submit(ByteData.sublistView(badBody));
      expect(badBodyReceipt.status, kStatusRejected);
      expect(badBodyReceipt.reason, kReasonBadFormat);
      expect(badBodyReceipt.seq, 0);

      // --- oversize frame (> 198 bytes).
      final oversize = Uint8List.fromList([
        ...goodBytes,
        ...List<int>.filled(kMaxMessageBytes - goodBytes.length + 1, 0xAA),
      ]);
      expect(oversize.length, greaterThan(kMaxMessageBytes));
      final oversizeReceipt = await submit(ByteData.sublistView(oversize));
      expect(oversizeReceipt.status, kStatusRejected);
      expect(oversizeReceipt.reason, kReasonBadFormat);
      expect(oversizeReceipt.seq, 0);
      expect(oversizeReceipt.type, kTypeLotCreate);
      expect(oversizeReceipt.actorId, hexEncode(alice.actorId));
      expect(
        oversizeReceipt.msgId,
        hexEncode(sha256(oversize).sublist(0, kMsgIdBytes)),
      );

      // --- DER-encoded signature appended instead of raw 64-byte r||s.
      final rawSig = goodBytes.sublist(goodBytes.length - kSignatureBytes);
      final derSig = rawToDer(rawSig);
      expect(derDecodeToRaw(derSig), rawSig);
      final unsignedPart =
          goodBytes.sublist(0, goodBytes.length - kSignatureBytes);
      final derFrame = Uint8List.fromList([...unsignedPart, ...derSig]);
      final derReceipt = await submit(ByteData.sublistView(derFrame));
      expect(derReceipt.status, kStatusRejected);
      expect(derReceipt.reason, kReasonBadFormat);
      expect(derReceipt.seq, 0);
      expect(derReceipt.actorId, hexEncode(alice.actorId));
      expect(
        derReceipt.msgId,
        hexEncode(sha256(derFrame).sublist(0, kMsgIdBytes)),
      );
      expect(verify(ledgerKeys.pubkey, hexDecode(derReceipt.signedBytes)),
          isTrue);

      // Malformed DER is rejected by the helper as well.
      expect(() => derDecodeToRaw([0x30, 0x00]), throwsA(isA<CodecException>()));
      // Raw signature framed bytes verify; DER bytes do not.
      expect(verify(alice.pubkey, goodBytes), isTrue);

      // None of the rejects above created a ledger entry or moved the head.
      final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 10);
      expect(page.entries, isEmpty);
      expect(page.headSeq, 0);
      expect(page.hasMore, isFalse);
    });

    test('accepted messages chain hashes; resubmit is idempotent', () async {
      final alice = await register(TestActor.fromSeed(4), 'generator');

      final id1 = alice.lotCreateId(weightG: 1000);
      final firstMessage = alice.lotCreate(weightG: 1000);
      final r1 = await submit(firstMessage);
      expect(r1.status, kStatusAccepted);
      expect(r1.reason, kReasonNone);
      expect(r1.seq, 1);
      expect(r1.msgId, hexEncode(id1));
      final hash1 = computeEntryHash(
        prevHash: kGenesisHash,
        msgIdBytes: id1,
        type: kTypeLotCreate,
        seq: 1,
      );
      expect(r1.head8, hexEncode(hash1.sublist(0, 8)));
      expectSignedReceipt(
        r1,
        ledgerKeys,
        msgId: id1,
        status: kStatusAccepted,
        reason: kReasonNone,
        fromId: alice.actorId,
      );

      // Stored receipt matches the returned receipt.
      final stored = await endpoints.ledger.getReceipt(sessionBuilder, bd(id1));
      expect(stored, isNotNull);
      expect(stored!.signedBytes, r1.signedBytes);
      expect(stored.seq, 1);

      // Resubmitting the exact same frame returns the same stored receipt and
      // does not add an entry.
      final again = await submit(alice.lotCreate(weightG: 1000));
      expect(again.signedBytes, r1.signedBytes);
      expect(again.seq, 1);
      expect(again.id, r1.id);

      // Second message extends the hash chain.
      final id2 = alice.lotCreateId(weightG: 2000);
      final r2 = await submit(alice.lotCreate(weightG: 2000));
      expect(r2.status, kStatusAccepted);
      expect(r2.seq, 2);
      final hash2 = computeEntryHash(
        prevHash: hash1,
        msgIdBytes: id2,
        type: kTypeLotCreate,
        seq: 2,
      );
      expect(r2.head8, hexEncode(hash2.sublist(0, 8)));

      final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 10);
      expect(page.headSeq, 2);
      expect(page.nextSeq, 2);
      expect(page.hasMore, isFalse);
      expect(page.entries.map((e) => e.seq), [1, 2]);
      expect(page.entries.map((e) => e.msgId), [hexEncode(id1), hexEncode(id2)]);
      expect(page.entries.map((e) => e.ledgerHash), [hexEncode(hash1), hexEncode(hash2)]);
      for (final entry in page.entries) {
        expect(entry.status, 'accepted');
        expect(entry.statusCode, kStatusAccepted);
        expect(entry.reasonCode, kReasonNone);
        expect(entry.actorId, hexEncode(alice.actorId));
        expect(entry.type, kTypeLotCreate);
      }
      expect(
        page.entries.first.bytes,
        hexEncode(firstMessage.buffer
            .asUint8List(firstMessage.offsetInBytes, firstMessage.lengthInBytes)),
      );

      final since1 = await endpoints.ledger.syncSince(sessionBuilder, 1, 10);
      expect(since1.entries.map((e) => e.seq), [2]);
      expect(since1.nextSeq, 2);
      expect(since1.hasMore, isFalse);
    });

    test('rate limit: 61st submit within a minute is rejected rate_limited',
        () async {
      final alice = await register(TestActor.fromSeed(5), 'generator');

      for (var i = 1; i <= 60; i++) {
        final r = await submit(alice.lotCreate(weightG: i));
        expect(r.status, kStatusAccepted, reason: 'submit $i');
        expect(r.seq, i);
      }

      final limitedId = alice.lotCreateId(weightG: 61);
      final limited = await submit(alice.lotCreate(weightG: 61));
      expect(limited.status, kStatusRejected);
      expect(limited.reason, kReasonRateLimited);
      expect(limited.seq, 0);
      expect(limited.msgId, hexEncode(limitedId));
      expect(await endpoints.ledger.getReceipt(sessionBuilder, bd(limitedId)),
          isNull);
      expect(verify(ledgerKeys.pubkey, hexDecode(limited.signedBytes)), isTrue);

      // Another actor is unaffected.
      final bob = await register(TestActor.fromSeed(6), 'collector');
      final bobReceipt = await submit(bob.lotCreate(weightG: 61));
      expect(bobReceipt.status, kStatusAccepted);
      expect(bobReceipt.seq, 61);

      // The rate-limited message did not consume a sequence number.
      final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 100);
      expect(page.headSeq, 61);
      expect(page.entries.length, 61);
      expect(page.entries.map((e) => e.seq).toSet().length, 61);
    });

    test('submitBatch enforces the hard cap of 64 and accepts 64 across actors',
        () async {
      final actors = <TestActor>[
        await register(TestActor.fromSeed(201), 'generator'),
        await register(TestActor.fromSeed(202), 'collector'),
        await register(TestActor.fromSeed(203), 'processor'),
        await register(TestActor.fromSeed(204), 'generator'),
      ];

      final batch = <ByteData>[
        for (var i = 0; i < kMaxSubmitBatchSize; i++)
          actors[i % actors.length].lotCreate(weightG: 100 + i),
      ];
      expect(batch.length, 64);

      // Hard cap: 65 messages throw before any message is processed.
      await expectLater(
        endpoints.ledger.submitBatch(sessionBuilder, [...batch, batch.first]),
        throwsA(isA<LedgerException>()
            .having((e) => e.code, 'code', 'batch_too_large')),
      );
      expect(
        (await endpoints.ledger.syncSince(sessionBuilder, 0, 10)).headSeq,
        0,
      );

      // Empty batch is a no-op.
      expect(await endpoints.ledger.submitBatch(sessionBuilder, const []),
          isEmpty);

      final receipts = await endpoints.ledger.submitBatch(sessionBuilder, batch);
      expect(receipts.length, 64);
      for (var i = 0; i < receipts.length; i++) {
        expect(receipts[i].status, kStatusAccepted, reason: 'index $i');
        expect(receipts[i].reason, kReasonNone);
        expect(receipts[i].seq, i + 1);
      }
      final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 100);
      expect(page.headSeq, 64);
      expect(page.entries.length, 64);
      expect(page.entries.map((e) => e.seq), List.generate(64, (i) => i + 1));
      expect(page.entries.map((e) => e.msgId).toSet().length, 64);
    });

    test(
        'checkpoints: no_entries, automatic every 20 entries, signed and '
        'Merkle-verifiable, latestCheckpoint covers remaining entries',
        () async {
      final alice = await register(TestActor.fromSeed(7), 'generator');

      await expectLater(
        endpoints.ledger.latestCheckpoint(sessionBuilder),
        throwsA(isA<LedgerException>()
            .having((e) => e.code, 'code', 'no_entries')),
      );

      for (var i = 0; i < 20; i++) {
        final r = await submit(alice.lotCreate(weightG: 10 + i));
        expect(r.status, kStatusAccepted);
        expect(r.seq, i + 1);
      }

      final cp = await endpoints.ledger.latestCheckpoint(sessionBuilder);
      expect(cp.seq, 20);
      expect(cp.fromSeq, 1);

      final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 50);
      expect(page.entries.length, 20);
      var prev = kGenesisHash;
      final hashes = <Uint8List>[];
      for (final entry in page.entries) {
        final hash = computeEntryHash(
          prevHash: prev,
          msgIdBytes: hexDecode(entry.msgId),
          type: entry.type,
          seq: entry.seq,
        );
        expect(entry.ledgerHash, hexEncode(hash));
        hashes.add(hash);
        prev = hash;
      }
      final expectedRoot = computeMerkleRoot(hashes);
      expect(cp.merkleRoot, hexEncode(expectedRoot));
      expect(cp.headHash, hexEncode(hashes.last));

      // The stored checkpoint frame is ledger-signed and carries the same data.
      final cpBytes = hexDecode(cp.signedBytes);
      expect(verify(ledgerKeys.pubkey, cpBytes), isTrue);
      final cpFrame = decode(cpBytes);
      expect(cpFrame.type, kTypeCheckpoint);
      expect(cpFrame.ledgerSigned, isTrue);
      expect(cpFrame.fromId, ledgerKeys.actorId);
      final cpBody = decodeBody(kTypeCheckpoint, cpFrame.body);
      expect(cpBody['seq'], 20);
      expect(cpBody['fromSeq'], 1);
      expect(hexEncode(cpBody['merkleRoot'] as List<int>), cp.merkleRoot);
      expect(hexEncode(cpBody['headHash'] as List<int>), cp.headHash);
      expect(cpBody['issuedAt'] as int, greaterThan(0));

      // Two more entries do not auto-create a checkpoint until the next
      // multiple of 20; latestCheckpoint creates one covering 21..22.
      expect((await submit(alice.lotCreate(weightG: 30))).seq, 21);
      expect((await submit(alice.lotCreate(weightG: 31))).seq, 22);

      final cp2 = await endpoints.ledger.latestCheckpoint(sessionBuilder);
      expect(cp2.seq, 22);
      expect(cp2.fromSeq, 21);
      final tail = await endpoints.ledger.syncSince(sessionBuilder, 20, 50);
      expect(tail.entries.map((e) => e.seq), [21, 22]);
      final tailRoot = computeMerkleRoot(<Uint8List>[
        for (final e in tail.entries) hexDecode(e.ledgerHash),
      ]);
      expect(cp2.merkleRoot, hexEncode(tailRoot));
      expect(cp2.headHash, tail.entries.last.ledgerHash);
      expect(verify(ledgerKeys.pubkey, hexDecode(cp2.signedBytes)), isTrue);

      // Repeated call returns the existing checkpoint unchanged.
      final cp2Again = await endpoints.ledger.latestCheckpoint(sessionBuilder);
      expect(cp2Again.id, cp2.id);
      expect(cp2Again.signedBytes, cp2.signedBytes);
    });

    test('syncSince pages, clamps limits, reports hasMore and includes rejects',
        () async {
      final alice = await register(TestActor.fromSeed(8), 'generator');

      for (var i = 1; i <= 5; i++) {
        expect((await submit(alice.lotCreate(weightG: i))).seq, i);
      }
      // Sequenced (semantic) reject: invalid weight is recorded in the ledger.
      final rejectedId = alice.lotCreateId(weightG: 0);
      final rejected = await submit(alice.lotCreate(weightG: 0));
      expect(rejected.status, kStatusRejected);
      expect(rejected.reason, kReasonInvalidWeight);
      expect(rejected.seq, 6);
      final storedRejected =
          await endpoints.ledger.getReceipt(sessionBuilder, bd(rejectedId));
      expect(storedRejected!.status, kStatusRejected);
      expect(storedRejected.reason, kReasonInvalidWeight);
      expect(storedRejected.seq, 6);

      // limit 0 clamps to 1.
      final zeroLimit = await endpoints.ledger.syncSince(sessionBuilder, 0, 0);
      expect(zeroLimit.entries.map((e) => e.seq), [1]);
      expect(zeroLimit.nextSeq, 1);
      expect(zeroLimit.headSeq, 6);
      expect(zeroLimit.hasMore, isTrue);

      final firstTwo = await endpoints.ledger.syncSince(sessionBuilder, 0, 2);
      expect(firstTwo.entries.map((e) => e.seq), [1, 2]);
      expect(firstTwo.nextSeq, 2);
      expect(firstTwo.hasMore, isTrue);

      final lastTwo = await endpoints.ledger.syncSince(sessionBuilder, 4, 2);
      expect(lastTwo.entries.map((e) => e.seq), [5, 6]);
      expect(lastTwo.nextSeq, 6);
      expect(lastTwo.headSeq, 6);
      expect(lastTwo.hasMore, isFalse);

      final last = lastTwo.entries.last;
      expect(last.msgId, hexEncode(rejectedId));
      expect(last.status, 'rejected');
      expect(last.statusCode, kStatusRejected);
      expect(last.reasonCode, kReasonInvalidWeight);
      expect(last.actorId, hexEncode(alice.actorId));

      final atHead = await endpoints.ledger.syncSince(sessionBuilder, 6, 500);
      expect(atHead.entries, isEmpty);
      expect(atHead.nextSeq, 6);
      expect(atHead.headSeq, 6);
      expect(atHead.hasMore, isFalse);

      // limit above 500 is clamped rather than rejected (still an empty page).
      final huge = await endpoints.ledger.syncSince(sessionBuilder, 6, 100000);
      expect(huge.entries, isEmpty);

      await expectLater(
        endpoints.ledger.syncSince(sessionBuilder, -1, 10),
        throwsA(isA<LedgerException>()
            .having((e) => e.code, 'code', 'invalid_argument')),
      );
    });

    test('existing v3 client message types are accepted generically', () async {
      final alice = await register(TestActor.fromSeed(11), 'collector');
      final receipt = await submit(alice.announce(nick: 'alice'));
      expect(receipt.status, kStatusAccepted);
      expect(receipt.reason, kReasonNone);
      expect(receipt.seq, 1);
      expect(receipt.type, kTypeAnnounce);
      final page = await endpoints.ledger.syncSince(sessionBuilder, 0, 10);
      expect(page.entries.single.type, kTypeAnnounce);
      expect(page.entries.single.status, 'accepted');
      // No lot effects: lot endpoints see nothing, lineage fails not found.
      final unknownLot = Uint8List(12);
      expect(await endpoints.lot.getLot(sessionBuilder, bd(unknownLot)), isNull);
      await expectLater(
        endpoints.lot.lineage(sessionBuilder, bd(unknownLot)),
        throwsA(isA<LedgerException>()
            .having((e) => e.code, 'code', 'lot_not_found')),
      );
    });
  });
}
