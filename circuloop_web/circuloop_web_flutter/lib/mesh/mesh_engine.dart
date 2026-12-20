import 'dart:async';

import 'mesh_models.dart';
import 'mesh_transport.dart';

/// Live routing metrics for one transport.
class MeshRouteStatus {
  const MeshRouteStatus({
    required this.transportId,
    required this.label,
    required this.medium,
    required this.speedRank,
    required this.available,
    required this.score,
    required this.latencyMs,
    required this.successes,
    required this.failures,
    required this.consecutiveFailures,
    required this.lastError,
  });

  final String transportId;
  final String label;
  final MeshMedium medium;
  final int speedRank;
  final bool available;
  final double score;
  final double? latencyMs;
  final int successes;
  final int failures;
  final int consecutiveFailures;
  final Object? lastError;
}

/// Immutable snapshot of the route chosen for a session, such as one chat.
///
/// The selection is made once from the engine's ranking at that moment and
/// carries only the transport id plus display metadata. Sends pinned to this
/// route never rerank, even if another transport later becomes faster.
class MeshRouteSelection {
  const MeshRouteSelection({
    required this.transportId,
    required this.label,
    required this.medium,
    required this.score,
    required this.latencyMs,
    required this.pickedAt,
  });

  final String transportId;
  final String label;
  final MeshMedium medium;
  final double score;
  final double? latencyMs;
  final DateTime pickedAt;
}

class _TransportMetrics {
  double? latencyMs;
  int successes = 0;
  int failures = 0;
  int consecutiveFailures = 0;
  Object? lastError;
}

class _AttemptOutcome {
  const _AttemptOutcome({
    required this.transportId,
    required this.ok,
    required this.count,
    required this.elapsedMs,
    this.error,
  });

  final String transportId;
  final bool ok;
  final int count;
  final double elapsedMs;
  final Object? error;
}

/// Multi-media mesh relay.
///
/// All registered transports are started at once and stay connected
/// simultaneously. Incoming envelopes are de-duplicated, emitted on the
/// content streams, and forwarded with a decremented TTL to every other active
/// medium so the mesh bridges Internet, LAN, browser and future native
/// Nearby/Bluetooth/SMS links.
///
/// Outbound sends default to [MeshRoutePolicy.adaptive]: every active medium
/// starts carrying the envelope, the fastest successful send determines the
/// latency and result, and the slower copies finish in the background. This
/// keeps all media bridged while always using the fastest working path.
///
/// A session such as an open chat can call [pickBestAvailable] once and then
/// send with [MeshRoutePolicy.pinned] and the selected transport id. Pinned
/// sends use only that route and never rerank or silently fall back.
class MeshEngine {
  MeshEngine({
    required this.selfId,
    List<MeshTransport> transports = const <MeshTransport>[],
    this.defaultTtl = MeshEnvelope.defaultTtl,
    this.attemptTimeout = const Duration(seconds: 15),
    int maxSeenEntries = 4096,
  }) : _seenEnvelopes = BoundedIdSet(maxSeenEntries),
       _seenContentIds = BoundedIdSet(maxSeenEntries) {
    for (final transport in transports) {
      _register(transport);
    }
  }

  final String selfId;
  final int defaultTtl;
  final Duration attemptTimeout;
  final BoundedIdSet _seenEnvelopes;
  final BoundedIdSet _seenContentIds;
  final Map<String, MeshTransport> _transports = <String, MeshTransport>{};
  final Map<String, StreamSubscription<MeshEnvelope>> _subscriptions =
      <String, StreamSubscription<MeshEnvelope>>{};
  final Map<String, _TransportMetrics> _metrics = <String, _TransportMetrics>{};
  final Set<Future<void>> _background = <Future<void>>{};

  final StreamController<MeshEnvelope> _envelopeController =
      StreamController<MeshEnvelope>.broadcast(sync: true);
  final StreamController<MeshContent> _contentController =
      StreamController<MeshContent>.broadcast(sync: true);

  bool _started = false;
  Future<void>? _startFuture;

  bool get isStarted => _started;

  List<MeshTransport> get transports =>
      List<MeshTransport>.unmodifiable(_transports.values);

  /// Every accepted envelope (after envelope-id de-duplication).
  Stream<MeshEnvelope> get incomingEnvelopes => _envelopeController.stream;

  /// Every fresh listing/chat item (after content-id de-duplication).
  Stream<MeshContent> get incomingContent => _contentController.stream;

  /// Status snapshots sorted fastest-first by current routing score.
  List<MeshRouteStatus> get statuses {
    final list =
        [
          for (final transport in _transports.values) _statusFor(transport),
        ]..sort((a, b) {
          final score = b.score.compareTo(a.score);
          if (score != 0) return score;
          return a.transportId.compareTo(b.transportId);
        });
    return List<MeshRouteStatus>.unmodifiable(list);
  }

  /// The highest ranked transport that is currently usable, or null.
  MeshTransport? get fastestTransport {
    final ranked = _rankedAvailable();
    return ranked.isEmpty ? null : ranked.first;
  }

  /// Snapshots the current best available route without starting or changing
  /// any transport. Call once when a session (for example a chat) opens,
  /// before sending anything pinned to the returned selection.
  MeshRouteSelection? pickBestAvailable() {
    final ranked = _rankedAvailable();
    if (ranked.isEmpty) return null;
    final status = _statusFor(ranked.first);
    return MeshRouteSelection(
      transportId: status.transportId,
      label: status.label,
      medium: status.medium,
      score: status.score,
      latencyMs: status.latencyMs,
      pickedAt: DateTime.now(),
    );
  }

  Future<void> addTransport(MeshTransport transport) async {
    _register(transport);
    if (_started) {
      await _startTransport(transport);
    }
  }

  Future<void> removeTransport(String transportId) async {
    final transport = _transports.remove(transportId);
    if (transport == null) return;
    _metrics.remove(transportId);
    await _subscriptions.remove(transportId)?.cancel();
    try {
      await transport.stop();
    } catch (_) {
      // Already failing/stopped; removal is best effort.
    }
  }

  void _register(MeshTransport transport) {
    final id = transport.info.id;
    if (_transports.containsKey(id)) {
      throw ArgumentError.value(id, 'transport', 'duplicate transport id');
    }
    _transports[id] = transport;
    _metrics[id] = _TransportMetrics();
  }

  /// Starts every transport concurrently. One failed medium never stops the
  /// other media from coming up. Concurrent callers share the same future so
  /// no caller observes a half-started mesh as ready.
  Future<void> start() {
    if (_started) return _startFuture ?? Future<void>.value();
    _started = true;
    final future = Future.wait([
      for (final transport in _transports.values) _startTransport(transport),
    ]).then((_) {});
    _startFuture = future;
    return future;
  }

  Future<void> _startTransport(MeshTransport transport) async {
    final id = transport.info.id;
    if (!_subscriptions.containsKey(id)) {
      _subscriptions[id] = transport.incoming.listen(
        (envelope) => _track(_handleIncoming(transport, envelope)),
        onError: (Object error) => _recordFailure(id, error),
      );
    }
    try {
      await transport.start();
    } catch (error) {
      _recordFailure(id, error);
    }
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    final subscriptions = _subscriptions.values.toList();
    _subscriptions.clear();
    await Future.wait([
      for (final subscription in subscriptions)
        subscription.cancel().catchError((Object _) {}),
    ]);
    await Future.wait([
      for (final transport in _transports.values)
        transport.stop().catchError((Object _) {}),
    ]);
  }

  Future<void> dispose() async {
    await stop();
    await _envelopeController.close();
    await _contentController.close();
  }

  Future<void> settle() async {
    while (_background.isNotEmpty) {
      await Future.wait(_background.toList());
      await Future<void>.delayed(Duration.zero);
    }
  }

  void _track(Future<void> future) {
    final tracked = () async {
      try {
        await future;
      } catch (_) {
        // Incoming handling is best effort and must never crash the mesh.
      }
    }();
    _background.add(tracked);
    tracked.whenComplete(() => _background.remove(tracked));
  }

  /// Creates a content envelope and sends it with [sendEnvelope].
  Future<MeshSendReport> sendContent(
    List<MeshContent> contents, {
    MeshRoutePolicy policy = MeshRoutePolicy.adaptive,
    Set<String> excludeTransportIds = const <String>{},
    String? pinnedTransportId,
    String? envelopeId,
    int? ttl,
  }) {
    if (contents.isEmpty) {
      throw ArgumentError.value(contents, 'contents', 'must not be empty');
    }
    return sendEnvelope(
      MeshEnvelope.content(
        senderId: selfId,
        contents: contents,
        envelopeId: envelopeId,
        ttl: ttl ?? defaultTtl,
      ),
      policy: policy,
      excludeTransportIds: excludeTransportIds,
      pinnedTransportId: pinnedTransportId,
    );
  }

  /// Sends an acknowledgement for content ids using the mesh.
  Future<MeshSendReport> sendAck(
    Iterable<String> contentIds, {
    MeshRoutePolicy policy = MeshRoutePolicy.adaptive,
    Set<String> excludeTransportIds = const <String>{},
    String? pinnedTransportId,
  }) {
    return sendEnvelope(
      MeshEnvelope.ack(
        senderId: selfId,
        contentIds: contentIds,
        ttl: defaultTtl,
      ),
      policy: policy,
      excludeTransportIds: excludeTransportIds,
      pinnedTransportId: pinnedTransportId,
    );
  }

  Future<MeshSendReport> sendEnvelope(
    MeshEnvelope envelope, {
    MeshRoutePolicy policy = MeshRoutePolicy.adaptive,
    Set<String> excludeTransportIds = const <String>{},
    String? pinnedTransportId,
  }) async {
    final ranked = _rankedAvailable(exclude: excludeTransportIds);
    if (ranked.isEmpty) {
      throw MeshTransportException('No mesh transports are available');
    }

    switch (policy) {
      case MeshRoutePolicy.pinned:
        final transportId = pinnedTransportId;
        if (transportId == null || transportId.isEmpty) {
          throw ArgumentError.notNull('pinnedTransportId');
        }
        final transport = _transports[transportId];
        if (transport == null || !transport.isAvailable) {
          throw MeshTransportException(
            'Pinned mesh transport "$transportId" is unavailable',
          );
        }
        final outcome = await _attempt(transport, envelope);
        if (!outcome.ok) {
          throw MeshTransportException(
            'Pinned mesh transport "$transportId" failed: ${outcome.error}',
            outcome.error,
          );
        }
        _markSent(envelope);
        return MeshSendReport(
          envelopeId: envelope.envelopeId,
          policy: policy,
          winnerTransportId: outcome.transportId,
          succeededTransportIds: {outcome.transportId},
          sentCounts: {outcome.transportId: outcome.count},
          failures: const <String, Object>{},
        );

      case MeshRoutePolicy.fastestOnly:
        final failures = <String, Object>{};
        for (final transport in ranked) {
          final outcome = await _attempt(transport, envelope);
          if (outcome.ok) {
            _markSent(envelope);
            return MeshSendReport(
              envelopeId: envelope.envelopeId,
              policy: policy,
              winnerTransportId: outcome.transportId,
              succeededTransportIds: {outcome.transportId},
              sentCounts: {outcome.transportId: outcome.count},
              failures: failures,
            );
          }
          failures[outcome.transportId] = outcome.error ?? 'unknown error';
        }
        throw MeshTransportException(
          'All mesh transports failed for ${envelope.envelopeId}: $failures',
        );

      case MeshRoutePolicy.allMedia:
        final outcomes = await Future.wait([
          for (final transport in ranked) _attempt(transport, envelope),
        ]);
        final succeeded = <String>{};
        final counts = <String, int>{};
        final failures = <String, Object>{};
        for (final outcome in outcomes) {
          if (outcome.ok) {
            succeeded.add(outcome.transportId);
            counts[outcome.transportId] = outcome.count;
          } else {
            failures[outcome.transportId] = outcome.error ?? 'unknown error';
          }
        }
        if (succeeded.isEmpty) {
          throw MeshTransportException(
            'All mesh transports failed for ${envelope.envelopeId}: $failures',
          );
        }
        _markSent(envelope);
        return MeshSendReport(
          envelopeId: envelope.envelopeId,
          policy: policy,
          winnerTransportId: outcomes
              .where((outcome) => outcome.ok)
              .reduce((a, b) => a.elapsedMs <= b.elapsedMs ? a : b)
              .transportId,
          succeededTransportIds: succeeded,
          sentCounts: counts,
          failures: failures,
        );

      case MeshRoutePolicy.adaptive:
        final completer = Completer<_AttemptOutcome>();
        final outcomes = <_AttemptOutcome>[];
        var completed = 0;
        final total = ranked.length;
        for (final transport in ranked) {
          final attempt = _attempt(transport, envelope).then((outcome) {
            outcomes.add(outcome);
            completed++;
            if (outcome.ok) {
              if (!completer.isCompleted) completer.complete(outcome);
            } else if (completed == total && !completer.isCompleted) {
              final failures = {
                for (final item in outcomes)
                  if (!item.ok) item.transportId: item.error ?? 'unknown error',
              };
              completer.completeError(
                MeshTransportException(
                  'All mesh transports failed for ${envelope.envelopeId}: '
                  '$failures',
                ),
              );
            }
            return outcome;
          });
          // Track every copy so tests/callers can await the slower media via
          // [settle], while the fastest result still returns immediately.
          _track(attempt.then((_) {}));
        }

        final winner = await completer.future;
        _markSent(envelope);
        final succeeded = <String>{};
        final counts = <String, int>{};
        final failures = <String, Object>{};
        for (final outcome in List<_AttemptOutcome>.of(outcomes)) {
          if (outcome.ok) {
            succeeded.add(outcome.transportId);
            counts[outcome.transportId] = outcome.count;
          } else {
            failures[outcome.transportId] = outcome.error ?? 'unknown error';
          }
        }
        return MeshSendReport(
          envelopeId: envelope.envelopeId,
          policy: policy,
          winnerTransportId: winner.transportId,
          succeededTransportIds: succeeded,
          sentCounts: counts,
          failures: failures,
        );
    }
  }

  List<MeshTransport> _rankedAvailable({Set<String> exclude = const {}}) {
    final list = _transports.values
        .where(
          (transport) =>
              !exclude.contains(transport.info.id) && transport.isAvailable,
        )
        .toList();
    list.sort((a, b) {
      final score = _scoreFor(b).compareTo(_scoreFor(a));
      if (score != 0) return score;
      return a.info.id.compareTo(b.info.id);
    });
    return list;
  }

  double _scoreFor(MeshTransport transport) {
    final metrics = _metrics[transport.info.id]!;
    final latencyPenalty = (metrics.latencyMs ?? 0) / 10.0;
    final failurePenalty = metrics.consecutiveFailures * 25.0;
    return transport.info.speedRank - latencyPenalty - failurePenalty;
  }

  MeshRouteStatus _statusFor(MeshTransport transport) {
    final metrics = _metrics[transport.info.id]!;
    return MeshRouteStatus(
      transportId: transport.info.id,
      label: transport.info.label,
      medium: transport.info.medium,
      speedRank: transport.info.speedRank,
      available: transport.isAvailable,
      score: _scoreFor(transport),
      latencyMs: metrics.latencyMs,
      successes: metrics.successes,
      failures: metrics.failures,
      consecutiveFailures: metrics.consecutiveFailures,
      lastError: metrics.lastError,
    );
  }

  Future<_AttemptOutcome> _attempt(
    MeshTransport transport,
    MeshEnvelope envelope,
  ) async {
    final stopwatch = Stopwatch()..start();
    try {
      final chunks = _chunkFor(transport, envelope);
      var sent = 0;
      for (final chunk in chunks) {
        final result = await transport.send(chunk).timeout(attemptTimeout);
        sent += result;
      }
      stopwatch.stop();
      final elapsedMs = stopwatch.elapsedMicroseconds / 1000.0;
      _recordSuccess(transport.info.id, elapsedMs);
      return _AttemptOutcome(
        transportId: transport.info.id,
        ok: true,
        count: sent,
        elapsedMs: elapsedMs,
      );
    } catch (error) {
      stopwatch.stop();
      _recordFailure(transport.info.id, error);
      return _AttemptOutcome(
        transportId: transport.info.id,
        ok: false,
        count: 0,
        elapsedMs: stopwatch.elapsedMicroseconds / 1000.0,
        error: error,
      );
    }
  }

  void _recordSuccess(String transportId, double elapsedMs) {
    final metrics = _metrics[transportId];
    if (metrics == null) return;
    final previous = metrics.latencyMs;
    metrics.latencyMs = previous == null
        ? elapsedMs
        : previous * 0.6 + elapsedMs * 0.4;
    metrics.successes++;
    metrics.consecutiveFailures = 0;
    metrics.lastError = null;
  }

  void _recordFailure(String transportId, Object error) {
    final metrics = _metrics[transportId];
    if (metrics == null) return;
    metrics.failures++;
    metrics.consecutiveFailures++;
    metrics.lastError = error;
  }

  bool _markSent(MeshEnvelope envelope) {
    final fresh = _seenEnvelopes.add(envelope.envelopeId);
    for (final content in envelope.contents) {
      _seenContentIds.add(content.id);
    }
    return fresh;
  }

  Future<void> _handleIncoming(
    MeshTransport source,
    MeshEnvelope envelope,
  ) async {
    if (envelope.senderId == selfId) return;
    if (!_seenEnvelopes.add(envelope.envelopeId)) return;

    switch (envelope.kind) {
      case MeshKind.content:
        final fresh = <MeshContent>[];
        for (final content in envelope.contents) {
          if (_seenContentIds.add(content.id)) fresh.add(content);
        }
        if (fresh.isEmpty) return;
        _envelopeController.add(envelope);
        for (final content in fresh) {
          _contentController.add(content);
        }
        if (envelope.ttl > 1) {
          final relay = envelope.copyWith(
            ttl: envelope.ttl - 1,
            contents: fresh,
          );
          try {
            await sendEnvelope(
              relay,
              policy: MeshRoutePolicy.adaptive,
              excludeTransportIds: {source.info.id},
            );
          } on MeshTransportException {
            // No other medium is available; local delivery already happened.
          }
        }

      case MeshKind.ack:
        _envelopeController.add(envelope);
        if (envelope.ttl > 1) {
          try {
            await sendEnvelope(
              envelope.withTtl(envelope.ttl - 1),
              policy: MeshRoutePolicy.adaptive,
              excludeTransportIds: {source.info.id},
            );
          } on MeshTransportException {
            // No other medium is available; the ack was still delivered locally.
          }
        }
    }
  }

  /// Splits an envelope to respect a transport's max payload. Chunk envelopes
  /// get deterministic id suffixes so receivers can de-duplicate them while
  /// content de-duplication keeps individual items idempotent.
  List<MeshEnvelope> _chunkFor(
    MeshTransport transport,
    MeshEnvelope envelope,
  ) {
    final max = transport.info.maxPayloadBytes;
    if (max <= 0 || envelope.byteLength <= max) return [envelope];
    switch (envelope.kind) {
      case MeshKind.content:
        final chunks = <MeshEnvelope>[];
        var batch = <MeshContent>[];
        void flush() {
          if (batch.isEmpty) return;
          chunks.add(
            envelope.copyWith(
              envelopeId: '${envelope.envelopeId}.c${chunks.length}',
              contents: batch,
            ),
          );
          batch = <MeshContent>[];
        }

        for (final item in envelope.contents) {
          final candidate = [...batch, item];
          final preview = envelope.copyWith(
            envelopeId: '${envelope.envelopeId}.c${chunks.length}',
            contents: candidate,
          );
          if (batch.isNotEmpty && preview.byteLength > max) {
            flush();
          }
          batch.add(item);
        }
        flush();
        return chunks.isEmpty ? [envelope] : chunks;

      case MeshKind.ack:
        final chunks = <MeshEnvelope>[];
        var batch = <String>[];
        void flush() {
          if (batch.isEmpty) return;
          chunks.add(
            envelope.copyWith(
              envelopeId: '${envelope.envelopeId}.a${chunks.length}',
              ackedContentIds: batch,
            ),
          );
          batch = <String>[];
        }

        for (final id in envelope.ackedContentIds) {
          final candidate = [...batch, id];
          final preview = envelope.copyWith(
            envelopeId: '${envelope.envelopeId}.a${chunks.length}',
            ackedContentIds: candidate,
          );
          if (batch.isNotEmpty && preview.byteLength > max) {
            flush();
          }
          batch.add(id);
        }
        flush();
        return chunks.isEmpty ? [envelope] : chunks;
    }
  }
}
