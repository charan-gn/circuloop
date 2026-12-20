import 'dart:async';

import 'package:circuloop_web_client/circuloop_web_client.dart';

import '../../listings_repository.dart';
import '../mesh_models.dart';
import '../mesh_transport.dart';

/// Internet transport backed by the Serverpod mesh endpoints.
///
/// Outbound content is relayed through `mesh.relay` (which proxies the ledger)
/// and inbound changes are pulled from `mesh.feed`. The feed cursor and item
/// ids are kept locally so the same listing/chat is never emitted twice.
class ServerpodMeshTransport implements MeshTransport {
  ServerpodMeshTransport(
    this._repository, {
    this.senderId = 'serverpod',
    this.limit = 100,
    this.pollInterval = const Duration(seconds: 10),
    int initialSince = 0,
    this.initialPoll = true,
    int maxSeenEntries = 4096,
  }) : _cursor = initialSince,
       _seenIds = BoundedIdSet(maxSeenEntries);

  final ListingsRepository _repository;
  final String senderId;
  final int limit;
  final Duration? pollInterval;
  final bool initialPoll;
  final BoundedIdSet _seenIds;

  final StreamController<MeshEnvelope> _incoming =
      StreamController<MeshEnvelope>.broadcast(sync: true);

  int _cursor;
  Timer? _timer;
  bool _started = false;
  bool _available = false;
  bool _polling = false;

  int get cursor => _cursor;

  @override
  MeshTransportInfo get info => const MeshTransportInfo(
    id: 'serverpod',
    medium: MeshMedium.internet,
    speedRank: 60,
    maxPayloadBytes: 400000,
    label: 'Serverpod mesh relay',
  );

  @override
  Stream<MeshEnvelope> get incoming => _incoming.stream;

  @override
  bool get isAvailable => _started && _available;

  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _available = true;
    final interval = pollInterval;
    if (interval != null && interval > Duration.zero) {
      _timer?.cancel();
      _timer = Timer.periodic(interval, (_) => unawaited(_pollSafely()));
    }
    if (initialPoll) {
      unawaited(_pollSafely());
    }
  }

  @override
  Future<void> stop() async {
    _started = false;
    _available = false;
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _pollSafely() async {
    try {
      await pullFeed();
    } catch (_) {
      // Availability is updated inside pullFeed; a later poll retries.
    }
  }

  /// Pulls one feed page, emits only unseen listings/chats, and advances the
  /// cursor. The cursor only moves after a successful repository response.
  Future<MeshFeedView> pullFeed({int? since, int? limit}) async {
    if (_polling) {
      return _repository.meshFeed(
        since: since ?? _cursor,
        limit: limit ?? this.limit,
      );
    }
    _polling = true;
    try {
      final feed = await _repository.meshFeed(
        since: since ?? _cursor,
        limit: limit ?? this.limit,
      );
      _available = true;
      if (feed.updatedAt > _cursor) _cursor = feed.updatedAt;

      final fresh = <MeshContent>[];
      for (final listing in feed.listings) {
        final content = MeshListing.fromListingView(listing);
        if (_seenIds.add(content.id)) fresh.add(content);
      }
      for (final chat in feed.chats) {
        final content = MeshChat.fromChatMessageView(chat);
        if (_seenIds.add(content.id)) fresh.add(content);
      }
      if (fresh.isNotEmpty) {
        _incoming.add(
          MeshEnvelope.content(senderId: senderId, contents: fresh),
        );
      }
      return feed;
    } catch (_) {
      _available = false;
      rethrow;
    } finally {
      _polling = false;
    }
  }

  @override
  Future<int> send(MeshEnvelope envelope) async {
    if (envelope.kind == MeshKind.ack) {
      // The ledger relay is the source of truth; acknowledgements are handled
      // by the content transports and need no extra HTTP call.
      return 0;
    }

    final listings = <ListingDraft>[];
    final chats = <MeshChatDraft>[];
    for (final content in envelope.contents) {
      switch (content) {
        case MeshListing():
          listings.add(content.toListingDraft());
        case MeshChat():
          chats.add(content.toChatDraft());
      }
    }
    if (listings.isEmpty && chats.isEmpty) return 0;

    try {
      final result = await _repository.relayMesh(
        MeshRelayRequest(listings: listings, chats: chats),
      );
      _available = true;
      for (final id in result.accepted) {
        _seenIds.add(id);
      }
      return result.accepted.length;
    } catch (error) {
      _available = false;
      throw MeshTransportException(
        'Serverpod mesh relay failed: $error',
        error,
      );
    }
  }

  Future<void> dispose() async {
    await stop();
    await _incoming.close();
  }
}
