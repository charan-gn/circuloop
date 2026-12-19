import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:circuloop_server/src/ledger/ledger_crypto.dart'
    show deriveChildLotId;

/// A deterministic test keypair plus builders for signed client frames.
class TestActor {
  final Uint8List privateKey;
  final Uint8List pubkey;
  final Uint8List actorId;

  TestActor._(this.privateKey, this.pubkey, this.actorId);

  factory TestActor.fromSeed(int seed) {
    final key = Uint8List.fromList([
      for (var i = 0; i < 32; i++) ((seed + 1) * 53 + i * 17 + (i * i) * 3) & 0xFF,
    ]);
    // Keep the scalar in [1, n-1]; the top byte of the P-256 order is 0xFF,
    // so forcing the first byte to 0x01..0x7F guarantees a valid scalar.
    key[0] = 0x10 + (seed % 0x60);
    final pub = publicKeyFromPrivateKey(key);
    return TestActor._(key, pub, actorIdFromPublicKey(pub));
  }

  /// Compressed pubkey as `ByteData` for `actor.register`.
  ByteData get pubkeyData => ByteData.sublistView(pubkey);

  /// Actor id as `ByteData` for read endpoints.
  ByteData get actorIdData => ByteData.sublistView(actorId);

  Uint8List unsigned({
    required int type,
    int ts = 1795000000,
    required List<int> body,
    List<int>? toId,
    int flags = 0,
  }) {
    final message = CirculoopMessage(
      type: type,
      ts: ts,
      fromId: actorId,
      toId: toId,
      body: body,
      flags: flags,
    );
    return message.unsignedBytes();
  }

  Uint8List signed({
    required int type,
    int ts = 1795000000,
    required List<int> body,
    List<int>? toId,
    int flags = 0,
  }) {
    final message = CirculoopMessage(
      type: type,
      ts: ts,
      fromId: actorId,
      toId: toId,
      body: body,
      flags: flags,
    );
    return signMessage(message: message, privateKey32: privateKey);
  }

  /// Deterministic message id for a frame produced with the same inputs.
  Uint8List idOf({
    required int type,
    int ts = 1795000000,
    required List<int> body,
    List<int>? toId,
    int flags = 0,
  }) =>
      messageIdFromUnsigned(unsigned(type: type, ts: ts, body: body, toId: toId, flags: flags));

  ByteData lotCreate({
    int material = 0,
    int condition = 0,
    int grade = 1,
    int contaminationBps = 250,
    required int weightG,
    int ts = 1795000000,
  }) {
    final bytes = signed(
      type: kTypeLotCreate,
      ts: ts,
      body: lotCreateBody(
        material: material,
        condition: condition,
        grade: grade,
        contaminationBps: contaminationBps,
        weightG: weightG,
      ),
    );
    return ByteData.sublistView(bytes);
  }

  Uint8List lotCreateId({
    int material = 0,
    int condition = 0,
    int grade = 1,
    int contaminationBps = 250,
    required int weightG,
    int ts = 1795000000,
  }) =>
      idOf(
        type: kTypeLotCreate,
        ts: ts,
        body: lotCreateBody(
          material: material,
          condition: condition,
          grade: grade,
          contaminationBps: contaminationBps,
          weightG: weightG,
        ),
      );

  ByteData handover(List<int> lotId, List<int> toActorId, {int ts = 1795000100}) =>
      ByteData.sublistView(signed(
        type: kTypeLotHandover,
        ts: ts,
        toId: toActorId,
        body: lotHandoverBody(lotId),
      ));

  ByteData receive(List<int> lotId, {int ts = 1795000200}) =>
      ByteData.sublistView(signed(
        type: kTypeLotReceive,
        ts: ts,
        body: lotReceiveBody(lotId),
      ));

  ByteData split(List<int> parentLotId, List<int> childWeightsG,
          {int ts = 1795000300}) =>
      ByteData.sublistView(signed(
        type: kTypeLotSplit,
        ts: ts,
        body: lotSplitBody(
          parentLotId: parentLotId,
          childWeightsG: childWeightsG,
        ),
      ));

  ByteData merge(int outputWeightG, List<List<int>> inputLotIds,
          {int ts = 1795000400}) =>
      ByteData.sublistView(signed(
        type: kTypeLotMerge,
        ts: ts,
        body: lotMergeBody(outputWeightG: outputWeightG, inputLotIds: inputLotIds),
      ));

  ByteData process(
    int process,
    List<int> inputLotId,
    List<LotProcessOutput> outputs, {
    int ts = 1795000500,
  }) =>
      ByteData.sublistView(signed(
        type: kTypeLotProcess,
        ts: ts,
        body: lotProcessBody(
          process: process,
          inputLotId: inputLotId,
          outputs: outputs,
        ),
      ));

  ByteData announce({String nick = 'tester', int ts = 1795000000}) =>
      ByteData.sublistView(signed(
        type: kTypeAnnounce,
        ts: ts,
        body: announceBody(pubkey, 0x0F, nick),
      ));
}

/// Deterministic child lot id, mirroring the documented derivation.
List<int> childLotId(String domain, List<int> msgIdBytes, int index) =>
    Uint8List.fromList(deriveChildLotId(
      domain: domain,
      msgIdBytes: msgIdBytes,
      index: index,
    )).toList();

/// `ByteData` view over raw bytes for endpoint calls.
ByteData bd(List<int> bytes) => ByteData.sublistView(Uint8List.fromList(bytes));

/// `ByteData` view over a hex-encoded id.
ByteData bdHex(String hex) => ByteData.sublistView(hexDecode(hex));
