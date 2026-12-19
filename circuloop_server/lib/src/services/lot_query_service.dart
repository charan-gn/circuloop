import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'domain.dart';
import 'lot_service.dart';
import 'mappers.dart';

class LotQueryService {
  static Future<LotLineageView?> lineage(Session session, String lotId) async {
    final target = await LotService.lot(session, lotId);
    if (target == null) return null;

    final lotRows = await dbQuery(
      session,
      'SELECT lot_id, source_lot_id FROM lots',
    );
    final eventRows = await dbQuery(
      session,
      'SELECT * FROM lot_event ORDER BY seq ASC, created_at ASC, event_id ASC',
    );
    final events = eventRows.map(lotEventViewFromRow).toList();

    final parents = <String, Set<String>>{};
    final children = <String, Set<String>>{};
    void addEdge(String parent, String child) {
      if (parent.isEmpty || child.isEmpty || parent == child) return;
      parents.putIfAbsent(child, () => <String>{}).add(parent);
      children.putIfAbsent(parent, () => <String>{}).add(child);
    }

    for (final row in lotRows) {
      final child = asString(row['lot_id']);
      final parent = asString(row['source_lot_id']);
      if (parent.isNotEmpty) addEdge(parent, child);
    }
    for (final event in events) {
      switch (event.type) {
        case NoticeType.lotSplit:
        case NoticeType.lotProcessed:
        case NoticeType.lotReceived:
          if (event.relatedLotId != null) {
            addEdge(event.lotId, event.relatedLotId!);
          }
        case NoticeType.lotMerged:
          final parentsFromPayload = _parentIds(event);
          if (event.relatedLotId != null) {
            addEdge(event.relatedLotId!, event.lotId);
          }
          for (final parent in parentsFromPayload) {
            addEdge(parent, event.lotId);
          }
        default:
          break;
      }
    }

    final ancestorSet = <String>{};
    final ancestorQueue = <String>[lotId];
    while (ancestorQueue.isNotEmpty) {
      final current = ancestorQueue.removeAt(0);
      for (final parent in parents[current] ?? const <String>{}) {
        if (parent == lotId || !ancestorSet.add(parent)) continue;
        ancestorQueue.add(parent);
      }
    }
    final ancestors = ancestorSet.toList().reversed.toList();

    final descendantSet = <String>{};
    final descendantQueue = <String>[lotId];
    while (descendantQueue.isNotEmpty) {
      final current = descendantQueue.removeAt(0);
      for (final child in children[current] ?? const <String>{}) {
        if (child == lotId || !descendantSet.add(child)) continue;
        descendantQueue.add(child);
      }
    }
    final descendants = descendantSet.toList();

    final connectedIds = <String>{
      ...ancestors,
      lotId,
      ...descendants,
    };
    final lots = <LotView>[];
    for (final id in connectedIds) {
      final view = await LotService.lot(session, id);
      if (view != null) lots.add(view);
    }
    final connectedEvents = <LotEventView>[];
    for (final event in events) {
      final involved = <String>{
        event.lotId,
        if (event.relatedLotId != null) event.relatedLotId!,
        ..._parentIds(event),
      };
      if (involved.any(connectedIds.contains)) {
        connectedEvents.add(event);
      }
    }
    connectedEvents.sort((a, b) {
      final bySeq = a.seq.compareTo(b.seq);
      if (bySeq != 0) return bySeq;
      return a.eventId.compareTo(b.eventId);
    });

    return LotLineageView(
      lotId: lotId,
      rootLotId: ancestors.isEmpty ? lotId : ancestors.first,
      ancestors: ancestors,
      descendants: descendants,
      lots: lots,
      events: connectedEvents,
    );
  }

  static List<String> _parentIds(LotEventView event) {
    try {
      final decoded = jsonDecode(event.payload);
      if (decoded is Map) {
        final raw = decoded['parentLotIds'];
        if (raw is List) {
          return [
            for (final item in raw)
              if (item != null) item.toString(),
          ];
        }
        final single = decoded['parentLotId'];
        if (single != null) return [single.toString()];
      }
    } catch (_) {
      // Ignore malformed event metadata and fall back to related_lot_id.
    }
    if (event.relatedLotId != null) return [event.relatedLotId!];
    return const [];
  }
}
