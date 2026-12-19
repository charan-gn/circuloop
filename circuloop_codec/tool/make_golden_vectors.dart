import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';

Object? _jsonSafe(Object? value) {
  if (value is Uint8List) return hexEncode(value);
  if (value is List) return [for (final e in value) _jsonSafe(e)];
  if (value is Map) {
    return {
      for (final e in value.entries) e.key.toString(): _jsonSafe(e.value),
    };
  }
  return value;
}

void main() {
  final clientKey = hexDecode('11' * 32);
  final client2Key = hexDecode('22' * 32);
  final ledgerKey = hexDecode('33' * 32);
  final clientPub = publicKeyFromPrivateKey(clientKey);
  final client2Pub = publicKeyFromPrivateKey(client2Key);
  final clientId = actorIdFromPublicKey(clientPub);
  final client2Id = actorIdFromPublicKey(client2Pub);

  const ts = 1795000000;

  final listingId = hexDecode('a1b2c3d4e5f60718293a4b5c');
  final orderId = hexDecode('b1b2c3d4e5f60718293a4b5c');
  final batchId = hexDecode('c1b2c3d4e5f60718293a4b5c');
  final lotId = hexDecode('d1b2c3d4e5f60718293a4b5c');
  final lotId2 = hexDecode('d2b2c3d4e5f60718293a4b5c');

  final vectors = <Map<String, dynamic>>[];

  void addVector(
    String name,
    int type,
    Uint8List body,
    List<int> privateKey, {
    Uint8List? toId,
    int flags = 0,
    bool ledgerSigned = false,
  }) {
    final pubkey = publicKeyFromPrivateKey(privateKey);
    final fromId = actorIdFromPublicKey(pubkey);
    final unsigned = encodeUnsigned(
      type: type,
      ts: ts,
      fromId: fromId,
      toId: toId,
      body: body,
      flags: flags | (ledgerSigned ? kFlagLedgerSigned : 0),
    );
    final signed = Uint8List.fromList([
      ...unsigned,
      ...signRawP256(privateKey, unsigned),
    ]);
    final decoded = decode(signed);
    if (!verify(pubkey, signed)) {
      throw StateError('vector $name failed verification');
    }
    if (hexEncode(decoded.id) != hexEncode(messageIdFromUnsigned(unsigned))) {
      throw StateError('vector $name msgId mismatch');
    }
    vectors.add({
      'name': name,
      'type': type,
      'typeName': messageTypeName(type),
      'ts': ts,
      'flags': decoded.flags,
      'toIdHex': toId == null ? null : hexEncode(toId),
      'signerPrivateKeyHex': hexEncode(privateKey),
      'signerPubkeyHex': hexEncode(pubkey),
      'body': _jsonSafe(decodeBody(type, body)),
      'bodyHex': hexEncode(body),
      'unsignedHex': hexEncode(unsigned),
      'msgIdHex': hexEncode(messageIdFromUnsigned(unsigned)),
      'signedMessageHex': hexEncode(signed),
      'signedLength': signed.length,
    });
  }

  // Existing v3 client types.
  addVector('announce', kTypeAnnounce,
      announceBody(clientPub, 0x0F, 'circuloop'), clientKey);
  addVector(
      'listing',
      kTypeListing,
      listingBody(
        crop: 1,
        qtyKg: 120,
        askPaise: 1500,
        region: 2,
        validUntil: ts + 3600,
        grade: 2,
        batchId: batchId,
      ),
      clientKey);
  addVector(
      'order',
      kTypeOrder,
      orderBody(
        listingId: listingId,
        qtyKg: 25,
        bidPaise: 1400,
        validUntil: ts + 1800,
      ),
      clientKey,
      toId: client2Id);
  addVector('order_accept', kTypeOrderAccept, orderIdBody(orderId), clientKey,
      toId: client2Id);
  addVector('order_cancel', kTypeOrderCancel, orderIdBody(orderId), clientKey,
      toId: client2Id);
  addVector('delivered', kTypeDelivered, orderIdBody(orderId), clientKey,
      toId: client2Id);
  addVector(
      'barter_offer',
      kTypeBarterOffer,
      barterOfferBody(
        giveCrop: 1,
        giveKg: 10,
        wantCrop: 2,
        wantKg: 4,
        region: 2,
        validUntil: ts + 7200,
      ),
      clientKey);
  addVector('barter_accept', kTypeBarterAccept, barterAcceptBody(orderId),
      clientKey,
      toId: client2Id);
  addVector(
      'tamper_alert',
      kTypeTamperAlert,
      tamperAlertBody(
        batchId: batchId,
        kind: 1,
        latMicro: 12897110,
        lonMicro: 77594610,
        detectedTs: ts,
      ),
      clientKey);
  addVector(
      'batch_register',
      kTypeBatchRegister,
      batchRegisterBody(
        crop: 1,
        weightKg: 500,
        harvestTs: ts - 86400,
        region: 2,
        grade: 1,
      ),
      clientKey);
  addVector('bind', kTypeBind, bindBody(batchId, client2Id), clientKey);

  // Existing v3 ledger-signed types.
  addVector(
      'price_table',
      kTypePriceTable,
      priceTableBody(
        region: 2,
        version: 7,
        asOf: ts,
        part: 1,
        parts: 1,
        rows: const [
          (crop: 1, pricePaise: 1500, trades: 12),
          (crop: 2, pricePaise: 420, trades: 3),
        ],
      ),
      ledgerKey,
      flags: kFlagLedgerSigned,
      toId: clientId,
      ledgerSigned: true);
  addVector(
      'price_beacon',
      kTypePriceBeacon,
      priceBeaconBody(
        region: 2,
        version: 7,
        hash8: hexDecode('0123456789abcdef'),
      ),
      ledgerKey,
      flags: kFlagLedgerSigned,
      toId: clientId,
      ledgerSigned: true);
  addVector(
      'receipt',
      kTypeReceipt,
      receiptBody(
        msgId: listingId,
        status: kStatusAccepted,
        reason: kReasonNone,
        seq: 42,
        head8: hexDecode('1122334455667788'),
      ),
      ledgerKey,
      flags: kFlagLedgerSigned,
      toId: clientId,
      ledgerSigned: true);
  addVector(
      'notice',
      kTypeNotice,
      noticeBody(
        kind: kNoticeLotSplit,
        refId: batchId,
        seq: 42,
        qtyG: 12000,
        detail: 2,
      ),
      ledgerKey,
      flags: kFlagLedgerSigned,
      toId: clientId,
      ledgerSigned: true);
  addVector(
      'checkpoint',
      kTypeCheckpoint,
      checkpointBody(
        seq: 20,
        fromSeq: 0,
        merkleRoot: List<int>.generate(32, (i) => i),
        headHash: List<int>.generate(32, (i) => 255 - i),
        issuedAt: ts,
      ),
      ledgerKey,
      flags: kFlagLedgerSigned,
      toId: clientId,
      ledgerSigned: true);

  // Part A lot types.
  addVector(
      'lot_create',
      kTypeLotCreate,
      lotCreateBody(
        material: 0,
        condition: 1,
        grade: 1,
        contaminationBps: 250,
        weightG: 50000,
      ),
      clientKey);
  addVector('lot_handover', kTypeLotHandover, lotHandoverBody(lotId), clientKey,
      toId: client2Id);
  addVector('lot_receive', kTypeLotReceive, lotReceiveBody(lotId), client2Key);
  addVector(
      'lot_split',
      kTypeLotSplit,
      lotSplitBody(
        parentLotId: lotId,
        childWeightsG: const [20000, 15000, 14000],
      ),
      clientKey);
  addVector(
      'lot_merge',
      kTypeLotMerge,
      lotMergeBody(
        outputWeightG: 39950,
        inputLotIds: [lotId, lotId2],
      ),
      clientKey);
  addVector(
      'lot_process',
      kTypeLotProcess,
      lotProcessBody(
        process: 5,
        inputLotId: lotId,
        outputs: const [
          LotProcessOutput(
            material: 1,
            grade: 2,
            contaminationBps: 900,
            weightG: 30000,
          ),
          LotProcessOutput(
            material: 1,
            grade: 4,
            contaminationBps: 4000,
            weightG: 9000,
          ),
        ],
      ),
      clientKey);

  final doc = {
    'protocolVersion': kProtocolVersion,
    'generatedBy': 'tool/make_golden_vectors.dart',
    'vectors': vectors,
  };
  final outFile = File('test/golden_vectors.json');
  outFile.parent.createSync(recursive: true);
  outFile.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(doc)}\n',
  );
  stdout.writeln('Wrote ${vectors.length} vectors to ${outFile.path}');
}
