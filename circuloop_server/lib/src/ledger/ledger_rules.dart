import 'package:circuloop_codec/circuloop_codec.dart';

import '../generated/protocol.dart';
import 'ledger_crypto.dart';
import 'ledger_support.dart';

Future<Map<String, dynamic>?> _loadLotRow(LedgerCtx ctx, String lotIdHex) async {
  final rows = await ctx.select(
    'SELECT * FROM "lot" WHERE "lotId" = @lotId',
    {'lotId': lotIdHex},
  );
  return firstRow(rows);
}

Future<Map<String, dynamic>?> _loadActorRow(
  LedgerCtx ctx,
  String actorIdHex,
) async {
  final rows = await ctx.select(
    'SELECT * FROM "actor" WHERE "actorId" = @actorId',
    {'actorId': actorIdHex},
  );
  return firstRow(rows);
}

/// Evaluates the Part A lot/semantic rules for a decoded, signed message that
/// passed authentication. Does not write anything; returns a [LedgerVerdict].
Future<LedgerVerdict> evaluateRules({
  required LedgerCtx ctx,
  required CirculoopMessage message,
  required Map<String, dynamic> body,
  required String msgIdHex,
  required int seq,
}) async {
  final type = message.type;
  final fromHex = hexEncode(message.fromId);
  final hasTo = message.toId != null;
  final toHex = hasTo ? hexEncode(message.toId!) : null;

  // Existing v3 client types are recorded as accepted without lot rules.
  if (!kLotTypes.contains(type)) {
    return const AcceptedVerdict([], {});
  }

  // Addressing rules shared by every lot message.
  if (type == kTypeLotHandover) {
    if (!hasTo) return const RejectedVerdict(kReasonInvalidAddressing);
    if (bytesEqual(message.toId!, message.fromId)) {
      return const RejectedVerdict(kReasonInvalidAddressing);
    }
  } else if (hasTo) {
    return const RejectedVerdict(kReasonInvalidAddressing);
  }

  switch (type) {
    case kTypeLotCreate:
      return _evaluateCreate(
        ctx: ctx,
        message: message,
        body: body,
        fromHex: fromHex,
        msgIdHex: msgIdHex,
        seq: seq,
      );
    case kTypeLotHandover:
      return _evaluateHandover(
        ctx: ctx,
        message: message,
        body: body,
        fromHex: fromHex,
        toHex: toHex!,
        msgIdHex: msgIdHex,
        seq: seq,
      );
    case kTypeLotReceive:
      return _evaluateReceive(
        ctx: ctx,
        message: message,
        body: body,
        fromHex: fromHex,
        msgIdHex: msgIdHex,
        seq: seq,
      );
    case kTypeLotSplit:
      return _evaluateSplit(
        ctx: ctx,
        body: body,
        fromHex: fromHex,
        msgIdHex: msgIdHex,
        seq: seq,
      );
    case kTypeLotMerge:
      return _evaluateMerge(
        ctx: ctx,
        body: body,
        fromHex: fromHex,
        msgIdHex: msgIdHex,
        seq: seq,
      );
    case kTypeLotProcess:
      return _evaluateProcess(
        ctx: ctx,
        body: body,
        fromHex: fromHex,
        msgIdHex: msgIdHex,
        seq: seq,
      );
  }
  return const RejectedVerdict(kReasonBadFormat);
}

int _asInt(Object? value) => value as int;

Future<LedgerVerdict> _evaluateCreate({
  required LedgerCtx ctx,
  required CirculoopMessage message,
  required Map<String, dynamic> body,
  required String fromHex,
  required String msgIdHex,
  required int seq,
}) async {
  final material = _asInt(body['material']);
  final condition = _asInt(body['condition']);
  final grade = _asInt(body['grade']);
  final contaminationBps = _asInt(body['contaminationBps']);
  final weightG = _asInt(body['weightG']);

  if (material < 0 || material >= kMaterialNames.length) {
    return const RejectedVerdict(kReasonInvalidMaterial);
  }
  if (condition < 0 || condition >= kConditionNames.length) {
    return const RejectedVerdict(kReasonInvalidCondition);
  }
  if (weightG <= 0) return const RejectedVerdict(kReasonInvalidWeight);
  if (contaminationBps < kContaminationMinBps ||
      contaminationBps > kContaminationMaxBps) {
    return const RejectedVerdict(kReasonInvalidContamination);
  }
  if (grade < 1 || grade > 4) {
    return const RejectedVerdict(kReasonInvalidGrade);
  }
  if (!gradeMatchesContamination(grade, contaminationBps)) {
    return const RejectedVerdict(kReasonGradeMismatch);
  }
  if (await _loadLotRow(ctx, msgIdHex) != null) {
    return const RejectedVerdict(kReasonDuplicateLot);
  }
  final lotIdBytes = hexDecode(msgIdHex);
  return AcceptedVerdict([
    InsertLotEffect(
      lotId: msgIdHex,
      material: material,
      condition: condition,
      grade: grade,
      contaminationBps: contaminationBps,
      weightG: weightG,
      ownerId: fromHex,
      status: 'held',
      originMsgId: msgIdHex,
    ),
    InsertEventEffect(
      lotId: msgIdHex,
      eventType: 'created',
      actorId: fromHex,
      seq: seq,
      msgId: msgIdHex,
      weightG: weightG,
    ),
    NoticeEffect(
      kind: kNoticeLotCreated,
      refId: lotIdBytes,
      qtyG: weightG,
      detail: 0,
      toActorId: fromHex,
    ),
  ], {msgIdHex});
}

Future<LedgerVerdict> _evaluateHandover({
  required LedgerCtx ctx,
  required CirculoopMessage message,
  required Map<String, dynamic> body,
  required String fromHex,
  required String toHex,
  required String msgIdHex,
  required int seq,
}) async {
  final lotIdHex = hexEncode(body['lotId'] as List<int>);
  final row = await _loadLotRow(ctx, lotIdHex);
  if (row == null) return PendingVerdict(lotIdHex);
  final lot = lotFromRow(row);
  if (lot.status == 'consumed') {
    return RejectedVerdict(kReasonAlreadyConsumed, qtyG: lot.weightG);
  }
  if (lot.ownerId != fromHex) {
    return RejectedVerdict(kReasonNotOwner, qtyG: lot.weightG);
  }
  if (lot.status != 'held') {
    return RejectedVerdict(kReasonLotNotHeld, qtyG: lot.weightG);
  }
  final receiverRow = await _loadActorRow(ctx, toHex);
  if (receiverRow == null) {
    return RejectedVerdict(kReasonUnknownActor, qtyG: lot.weightG);
  }
  final receiver = actorFromRow(receiverRow);
  if (receiver.status != 'active') {
    return RejectedVerdict(kReasonActorSuspended, qtyG: lot.weightG);
  }
  return AcceptedVerdict([
    UpdateLotEffect(
      lot.lotId,
      status: 'in_transit',
      pendingReceiverId: toHex,
      pendingSenderId: fromHex,
    ),
    InsertEventEffect(
      lotId: lot.lotId,
      eventType: 'handover',
      actorId: fromHex,
      seq: seq,
      msgId: msgIdHex,
      weightG: lot.weightG,
    ),
    NoticeEffect(
      kind: kNoticeLotHandover,
      refId: hexDecode(lot.lotId),
      qtyG: lot.weightG,
      detail: 0,
      toActorId: toHex,
    ),
  ], {lot.lotId});
}

Future<LedgerVerdict> _evaluateReceive({
  required LedgerCtx ctx,
  required CirculoopMessage message,
  required Map<String, dynamic> body,
  required String fromHex,
  required String msgIdHex,
  required int seq,
}) async {
  final lotIdHex = hexEncode(body['lotId'] as List<int>);
  final row = await _loadLotRow(ctx, lotIdHex);
  if (row == null) return PendingVerdict(lotIdHex);
  final lot = lotFromRow(row);
  if (lot.status == 'consumed') {
    return RejectedVerdict(kReasonAlreadyConsumed, qtyG: lot.weightG);
  }
  if (lot.status == 'in_transit') {
    if (lot.pendingReceiverId != fromHex) {
      return RejectedVerdict(kReasonWrongReceiver, qtyG: lot.weightG);
    }
    final sender = lot.pendingSenderId ?? lot.ownerId;
    return AcceptedVerdict([
      UpdateLotEffect(
        lot.lotId,
        status: 'held',
        ownerId: fromHex,
        clearPendingReceiver: true,
        clearPendingSender: true,
      ),
      InsertEventEffect(
        lotId: lot.lotId,
        eventType: 'received',
        actorId: fromHex,
        seq: seq,
        msgId: msgIdHex,
        weightG: lot.weightG,
      ),
      NoticeEffect(
        kind: kNoticeLotReceived,
        refId: hexDecode(lot.lotId),
        qtyG: lot.weightG,
        detail: 0,
        toActorId: sender,
      ),
    ], {lot.lotId});
  }
  // Held by someone else: the handover has not arrived yet.
  if (lot.ownerId == fromHex) {
    return RejectedVerdict(kReasonLotNotHeld, qtyG: lot.weightG);
  }
  return PendingVerdict(lotIdHex, qtyG: lot.weightG);
}

Future<LedgerVerdict> _evaluateSplit({
  required LedgerCtx ctx,
  required Map<String, dynamic> body,
  required String fromHex,
  required String msgIdHex,
  required int seq,
}) async {
  final parentIdHex = hexEncode(body['parentLotId'] as List<int>);
  final weights = (body['childWeightsG'] as List).cast<int>();
  final row = await _loadLotRow(ctx, parentIdHex);
  if (row == null) return PendingVerdict(parentIdHex);
  final parent = lotFromRow(row);
  if (parent.status == 'consumed') {
    return RejectedVerdict(kReasonAlreadyConsumed, qtyG: parent.weightG);
  }
  if (parent.ownerId != fromHex) {
    return RejectedVerdict(kReasonNotOwner, qtyG: parent.weightG);
  }
  if (parent.status != 'held') {
    return RejectedVerdict(kReasonLotNotHeld, qtyG: parent.weightG);
  }
  for (final weight in weights) {
    if (weight <= 0) {
      return RejectedVerdict(kReasonInvalidWeight, qtyG: parent.weightG);
    }
  }
  final sum = weights.fold<int>(0, (a, b) => a + b);
  if (sum > parent.weightG) {
    return RejectedVerdict(kReasonMassBalanceViolation,
        qtyG: parent.weightG);
  }

  final msgIdBytes = hexDecode(msgIdHex);
  final childIds = <String>[
    for (var i = 0; i < weights.length; i++)
      hexEncode(deriveChildLotId(
        domain: 'split',
        msgIdBytes: msgIdBytes,
        index: i,
      )),
  ];
  for (final childId in childIds) {
    if (await _loadLotRow(ctx, childId) != null) {
      return const RejectedVerdict(kReasonDuplicateLot);
    }
  }

  final effects = <LedgerEffect>[
    UpdateLotEffect(parent.lotId, status: 'consumed'),
    InsertEventEffect(
      lotId: parent.lotId,
      eventType: 'split',
      actorId: fromHex,
      seq: seq,
      msgId: msgIdHex,
      childLotIds: childIds,
      weightG: parent.weightG,
    ),
  ];
  final touched = <String>{parent.lotId};
  for (var i = 0; i < childIds.length; i++) {
    final childId = childIds[i];
    touched.add(childId);
    effects.add(InsertLotEffect(
      lotId: childId,
      material: parent.material,
      condition: parent.condition,
      grade: parent.grade,
      contaminationBps: parent.contaminationBps,
      weightG: weights[i],
      ownerId: fromHex,
      status: 'held',
      originMsgId: msgIdHex,
    ));
    effects.add(InsertEventEffect(
      lotId: childId,
      eventType: 'split_child',
      actorId: fromHex,
      seq: seq,
      msgId: msgIdHex,
      parentLotIds: [parent.lotId],
      weightG: weights[i],
    ));
  }
  effects.add(NoticeEffect(
    kind: kNoticeLotSplit,
    refId: hexDecode(parent.lotId),
    qtyG: parent.weightG,
    detail: weights.length,
    toActorId: fromHex,
  ));
  return AcceptedVerdict(effects, touched);
}

Future<LedgerVerdict> _evaluateMerge({
  required LedgerCtx ctx,
  required Map<String, dynamic> body,
  required String fromHex,
  required String msgIdHex,
  required int seq,
}) async {
  final outputWeightG = _asInt(body['outputWeightG']);
  final inputIds = <String>[
    for (final id in body['inputLotIds'] as List) hexEncode(id as List<int>),
  ];
  if (inputIds.toSet().length != inputIds.length) {
    return const RejectedVerdict(kReasonInvalidMerge);
  }
  final inputs = <Lot>[];
  for (final inputId in inputIds) {
    final row = await _loadLotRow(ctx, inputId);
    if (row == null) return PendingVerdict(inputId);
    inputs.add(lotFromRow(row));
  }
  final material = inputs.first.material;
  if (inputs.any((lot) => lot.material != material)) {
    return const RejectedVerdict(kReasonIncompatibleMaterial);
  }
  for (final lot in inputs) {
    if (lot.status == 'consumed') {
      return RejectedVerdict(kReasonAlreadyConsumed, qtyG: lot.weightG);
    }
    if (lot.ownerId != fromHex) {
      return RejectedVerdict(kReasonNotOwner, qtyG: lot.weightG);
    }
    if (lot.status != 'held') {
      return RejectedVerdict(kReasonLotNotHeld, qtyG: lot.weightG);
    }
  }
  if (outputWeightG <= 0) {
    return const RejectedVerdict(kReasonInvalidWeight);
  }
  final sumInputs = inputs.fold<int>(0, (a, lot) => a + lot.weightG);
  final tolerance = mergeToleranceG(sumInputs);
  if ((outputWeightG - sumInputs).abs() > tolerance) {
    return RejectedVerdict(kReasonMergeVarianceExceeded, qtyG: sumInputs);
  }
  final outputIdBytes = deriveChildLotId(
    domain: 'merge',
    msgIdBytes: hexDecode(msgIdHex),
    index: 0,
  );
  final outputIdHex = hexEncode(outputIdBytes);
  if (await _loadLotRow(ctx, outputIdHex) != null) {
    return const RejectedVerdict(kReasonDuplicateLot);
  }

  var totalWeight = 0;
  var weightedContamination = 0;
  var worstCondition = 0;
  for (final lot in inputs) {
    totalWeight += lot.weightG;
    weightedContamination += lot.contaminationBps * lot.weightG;
    if (lot.condition > worstCondition) worstCondition = lot.condition;
  }
  final outputContamination = weightedContamination ~/ totalWeight;
  final outputGrade = gradeForContaminationBps(outputContamination);

  final effects = <LedgerEffect>[];
  final touched = <String>{outputIdHex};
  for (final lot in inputs) {
    touched.add(lot.lotId);
    effects.add(UpdateLotEffect(lot.lotId, status: 'consumed'));
    effects.add(InsertEventEffect(
      lotId: lot.lotId,
      eventType: 'merged',
      actorId: fromHex,
      seq: seq,
      msgId: msgIdHex,
      childLotIds: [outputIdHex],
      weightG: lot.weightG,
    ));
  }
  effects.add(InsertLotEffect(
    lotId: outputIdHex,
    material: material,
    condition: worstCondition,
    grade: outputGrade,
    contaminationBps: outputContamination,
    weightG: outputWeightG,
    ownerId: fromHex,
    status: 'held',
    originMsgId: msgIdHex,
  ));
  effects.add(InsertEventEffect(
    lotId: outputIdHex,
    eventType: 'merge_child',
    actorId: fromHex,
    seq: seq,
    msgId: msgIdHex,
    parentLotIds: List<String>.of(inputIds),
    weightG: outputWeightG,
  ));
  effects.add(NoticeEffect(
    kind: kNoticeLotMerged,
    refId: outputIdBytes,
    qtyG: outputWeightG,
    detail: inputIds.length,
    toActorId: fromHex,
  ));
  return AcceptedVerdict(effects, touched);
}

Future<LedgerVerdict> _evaluateProcess({
  required LedgerCtx ctx,
  required Map<String, dynamic> body,
  required String fromHex,
  required String msgIdHex,
  required int seq,
}) async {
  final process = _asInt(body['process']);
  final inputIdHex = hexEncode(body['inputLotId'] as List<int>);
  final outputs = (body['outputs'] as List).cast<Map<String, dynamic>>();

  if (process < 1 || process >= kProcessNames.length) {
    return const RejectedVerdict(kReasonInvalidProcess);
  }
  for (final output in outputs) {
    final material = _asInt(output['material']);
    final grade = _asInt(output['grade']);
    final contaminationBps = _asInt(output['contaminationBps']);
    final weightG = _asInt(output['weightG']);
    if (material < 0 || material >= kMaterialNames.length) {
      return const RejectedVerdict(kReasonInvalidMaterial);
    }
    if (grade < 1 || grade > 4) {
      return const RejectedVerdict(kReasonInvalidGrade);
    }
    if (contaminationBps < kContaminationMinBps ||
        contaminationBps > kContaminationMaxBps) {
      return const RejectedVerdict(kReasonInvalidContamination);
    }
    if (!gradeMatchesContamination(grade, contaminationBps)) {
      return const RejectedVerdict(kReasonGradeMismatch);
    }
    if (weightG <= 0) {
      return const RejectedVerdict(kReasonInvalidWeight);
    }
  }

  final row = await _loadLotRow(ctx, inputIdHex);
  if (row == null) return PendingVerdict(inputIdHex);
  final input = lotFromRow(row);
  if (input.status == 'consumed') {
    return RejectedVerdict(kReasonAlreadyConsumed, qtyG: input.weightG);
  }
  if (input.ownerId != fromHex) {
    return RejectedVerdict(kReasonNotOwner, qtyG: input.weightG);
  }
  if (input.status != 'held') {
    return RejectedVerdict(kReasonLotNotHeld, qtyG: input.weightG);
  }
  final yieldBps = kProcessYieldBps[process];
  final maxOutput = input.weightG * yieldBps ~/ 10000;
  final totalOutput = outputs.fold<int>(
    0,
    (a, o) => a + _asInt(o['weightG']),
  );
  if (totalOutput > maxOutput) {
    return RejectedVerdict(kReasonYieldExceeded, qtyG: input.weightG);
  }

  final msgIdBytes = hexDecode(msgIdHex);
  final outputIds = <String>[
    for (var i = 0; i < outputs.length; i++)
      hexEncode(deriveChildLotId(
        domain: 'process',
        msgIdBytes: msgIdBytes,
        index: i,
      )),
  ];
  for (final outputId in outputIds) {
    if (await _loadLotRow(ctx, outputId) != null) {
      return const RejectedVerdict(kReasonDuplicateLot);
    }
  }

  final effects = <LedgerEffect>[
    UpdateLotEffect(input.lotId, status: 'consumed'),
    InsertEventEffect(
      lotId: input.lotId,
      eventType: 'processed',
      actorId: fromHex,
      seq: seq,
      msgId: msgIdHex,
      childLotIds: outputIds,
      weightG: input.weightG,
    ),
  ];
  final touched = <String>{input.lotId};
  for (var i = 0; i < outputs.length; i++) {
    final output = outputs[i];
    final outputId = outputIds[i];
    final weightG = _asInt(output['weightG']);
    touched.add(outputId);
    effects.add(InsertLotEffect(
      lotId: outputId,
      material: _asInt(output['material']),
      condition: input.condition,
      grade: _asInt(output['grade']),
      contaminationBps: _asInt(output['contaminationBps']),
      weightG: weightG,
      ownerId: fromHex,
      status: 'held',
      originMsgId: msgIdHex,
    ));
    effects.add(InsertEventEffect(
      lotId: outputId,
      eventType: 'process_child',
      actorId: fromHex,
      seq: seq,
      msgId: msgIdHex,
      parentLotIds: [input.lotId],
      weightG: weightG,
    ));
  }
  effects.add(NoticeEffect(
    kind: kNoticeLotProcessed,
    refId: hexDecode(input.lotId),
    qtyG: input.weightG,
    detail: process,
    toActorId: fromHex,
  ));
  return AcceptedVerdict(effects, touched);
}
