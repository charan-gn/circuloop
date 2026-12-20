import 'dart:async';
import 'dart:collection';

import 'package:circuloop_web_client/circuloop_web_client.dart';

import 'listings_repository.dart';
import 'mesh/mesh_engine.dart';
import 'mesh/mesh_models.dart';
import 'mesh/mesh_transport.dart';

/// Incremental mesh sync on top of [ListingsRepository].
///
/// The Python ledger owns the mesh feed cursor and idempotent relay. This keeps
/// the last cursor and a de-duplicated cache of listings/chats received from the
/// feed and from any attached [MeshEngine] (LAN/browser/native peer media), so
/// the main app can pull mesh updates and relay local batches through Serverpod
/// without knowing the wire models.
class MeshSync {
  MeshSync(
    this._repository, {
    this.since = 0,
    this.limit = 100,
    MeshEngine? engine,
    String? senderId,
  }) : _engine = engine,
       _senderId = senderId ?? engine?.selfId ?? 'circuloop-${Uuid().v4()}' {
    if (engine != null) {
      _engineSubscription = engine.incomingContent.listen(_mergeContent);
    }
  }

  final ListingsRepository _repository;
  final int limit;
  final MeshEngine? _engine;
  final String _senderId;
  int since;
  StreamSubscription<MeshContent>? _engineSubscription;
  final Map<String, ListingView> _listings = <String, ListingView>{};
  final Map<String, ChatMessageView> _chats = <String, ChatMessageView>{};

  List<ListingView> get listings => UnmodifiableListView(_listings.values);

  List<ChatMessageView> get chats => UnmodifiableListView(_chats.values);

  MeshEngine? get engine => _engine;

  List<MeshRouteStatus> get meshStatus =>
      _engine?.statuses ?? const <MeshRouteStatus>[];

  /// Picks the best currently available mesh route once for a session.
  ///
  /// The engine is started (or joined if already starting) so every transport
  /// has had a chance to connect, then the ranking is snapshotted. Callers
  /// should keep the returned selection and pass it to [publishChat] instead
  /// of selecting again for each message.
  Future<MeshRouteSelection?> selectChatRoute() async {
    final engine = _engine;
    if (engine == null) return null;
    await engine.start();
    return engine.pickBestAvailable();
  }

  /// Starts every transport attached to the engine simultaneously.
  Future<void> startMesh() async {
    await _engine?.start();
  }

  Future<void> stopMesh() async {
    await _engine?.stop();
    await _engineSubscription?.cancel();
    _engineSubscription = null;
  }

  void _mergeContent(MeshContent content) {
    switch (content) {
      case MeshListing():
        _listings.putIfAbsent(content.id, () => content.toListingView());
      case MeshChat():
        _chats.putIfAbsent(content.id, () => content.toChatMessageView());
    }
  }

  /// Pulls listings and chats created after [since] and caches them by id.
  ///
  /// The cursor only advances after a successful response, so a failed pull
  /// can safely be retried with the same cursor.
  Future<MeshFeedView> pull() async {
    final feed = await _repository.meshFeed(since: since, limit: limit);
    for (final listing in feed.listings) {
      _listings[listing.listingId] = listing;
    }
    for (final chat in feed.chats) {
      _chats[chat.messageId] = chat;
    }
    if (feed.updatedAt > since) {
      since = feed.updatedAt;
    }
    return feed;
  }

  /// Relays local listings and chats. The ledger relay is idempotent by id.
  ///
  /// When a [MeshEngine] is attached, the same batch is also fanned out over
  /// every non-Serverpod medium so peers on LAN/browser/native links receive it
  /// immediately without waiting for the next feed poll.
  Future<MeshRelayResult> relay({
    List<ListingDraft> listings = const <ListingDraft>[],
    List<MeshChatDraft> chats = const <MeshChatDraft>[],
  }) async {
    final request = MeshRelayRequest(listings: listings, chats: chats);
    final result = await _repository.relayMesh(request);
    final engine = _engine;
    if (engine != null && (listings.isNotEmpty || chats.isNotEmpty)) {
      final contents = <MeshContent>[
        for (final listing in listings) MeshListing.fromDraft(listing),
        for (final chat in chats) MeshChat.fromDraft(chat),
      ];
      final serverpodTransportIds = <String>{
        for (final transport in engine.transports)
          if (transport.info.medium == MeshMedium.internet) transport.info.id,
      };
      unawaited(() async {
        try {
          await engine.sendEnvelope(
            MeshEnvelope.content(senderId: _senderId, contents: contents),
            excludeTransportIds: serverpodTransportIds,
          );
        } catch (_) {
          // No additional medium is available; the Serverpod relay succeeded.
        }
      }());
    }
    return result;
  }

  /// Sends content directly through the multi-media engine without going
  /// through the ledger feed first. Useful for LAN-only/offline relay.
  ///
  /// When [route] is supplied, the send is pinned to that route and the engine
  /// will not rerank or fall back to another transport. [policy] is ignored in
  /// that case.
  Future<MeshSendReport> publishContent(
    List<MeshContent> contents, {
    MeshRoutePolicy policy = MeshRoutePolicy.adaptive,
    Set<String> excludeTransportIds = const <String>{},
    MeshRouteSelection? route,
  }) async {
    final engine = _engine;
    if (engine == null) {
      throw StateError('MeshSync has no MeshEngine attached');
    }
    final report = await engine.sendEnvelope(
      MeshEnvelope.content(senderId: _senderId, contents: contents),
      policy: route == null ? policy : MeshRoutePolicy.pinned,
      excludeTransportIds: excludeTransportIds,
      pinnedTransportId: route?.transportId,
    );
    if (report.sentCounts.values.any((count) => count > 0)) {
      for (final content in contents) {
        _mergeContent(content);
      }
    }
    return report;
  }

  Future<MeshSendReport> publishListing(
    ListingDraft draft, {
    MeshRoutePolicy policy = MeshRoutePolicy.adaptive,
    MeshRouteSelection? route,
  }) {
    final content = MeshListing.fromDraft(draft);
    return publishContent([content], policy: policy, route: route);
  }

  Future<MeshSendReport> publishChat(
    MeshChatDraft draft, {
    MeshRoutePolicy policy = MeshRoutePolicy.adaptive,
    MeshRouteSelection? route,
  }) {
    final content = MeshChat.fromDraft(draft);
    return publishContent([content], policy: policy, route: route);
  }
}
