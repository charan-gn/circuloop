// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:circuloop_web_client/circuloop_web_client.dart';
import 'package:circuloop_web/listings_repository.dart';
import 'package:circuloop_web/market/market_app.dart';
import 'package:circuloop_web/market/nearby_api.dart';
import 'package:circuloop_web/market/profile_store.dart';
import 'package:circuloop_web/mesh/mesh_engine.dart';
import 'package:circuloop_web/mesh/mesh_transport.dart';
import 'package:circuloop_web/mesh_sync.dart';

import 'support/fake_mesh_transport.dart';

class FakeListingsRepository implements ListingsRepository {
  FakeListingsRepository({
    List<ListingView>? listings,
    Map<String, List<ChatMessageView>>? messages,
  }) : listings = listings ?? [],
       messagesByListing = messages ?? {};

  List<ListingView> listings;
  final Map<String, List<ChatMessageView>> messagesByListing;
  int failSendCount = 0;
  int _sequence = 0;

  @override
  Future<List<ListingView>> listListings() async =>
      List<ListingView>.unmodifiable(listings);

  @override
  Future<ListingView> createListing(ListingDraft draft) async {
    final now = DateTime.now().millisecondsSinceEpoch + _sequence++;
    final listing = ListingView(
      listingId: draft.listingId ?? 'listing-$_sequence',
      lotId: draft.lotId ?? 'lot-$_sequence',
      material: draft.material,
      condition: draft.condition,
      weightKg: draft.weightKg,
      note: draft.note,
      lat: draft.lat,
      lon: draft.lon,
      ownerId: draft.ownerId,
      actorName: draft.actorName,
      ts: now,
      createdAt: now,
      updatedAt: now,
      messageCount: 0,
    );
    listings = [listing, ...listings];
    messagesByListing[listing.listingId] = [];
    return listing;
  }

  @override
  Future<List<ChatMessageView>> listMessages(String listingId) async =>
      List<ChatMessageView>.unmodifiable(
        messagesByListing[listingId] ?? const [],
      );

  @override
  Future<ChatMessageView> sendMessage(
    String listingId,
    MessageDraft draft,
  ) async {
    if (failSendCount > 0) {
      failSendCount--;
      throw Exception('network down');
    }
    final now = DateTime.now().millisecondsSinceEpoch + _sequence++;
    final message = ChatMessageView(
      messageId: draft.messageId ?? 'message-$_sequence',
      listingId: listingId,
      senderId: draft.senderId,
      senderName: draft.senderName ?? draft.senderId,
      body: draft.body,
      ts: now,
      createdAt: now,
    );
    final messages = [...?messagesByListing[listingId], message];
    messagesByListing[listingId] = messages;
    listings = listings
        .map(
          (listing) => listing.listingId == listingId
              ? listing.copyWith(
                  messageCount: messages.length,
                  lastMessageAt: now,
                )
              : listing,
        )
        .toList(growable: false);
    return message;
  }

  @override
  Future<MeshFeedView> meshFeed({int since = 0, int limit = 100}) async {
    final listings = this.listings.where((l) => l.createdAt > since).toList();
    final chats = messagesByListing.values
        .expand((messages) => messages)
        .where((message) => message.createdAt > since)
        .toList();
    final stamps = [
      ...listings.map((listing) => listing.createdAt),
      ...chats.map((message) => message.createdAt),
    ];
    return MeshFeedView(
      updatedAt: stamps.isEmpty
          ? since
          : stamps.reduce((a, b) => a > b ? a : b),
      serverTime: DateTime.now().millisecondsSinceEpoch,
      listings: listings,
      chats: chats,
    );
  }

  @override
  Future<MeshRelayResult> relayMesh(MeshRelayRequest request) async {
    final acceptedListings = <String>[];
    for (final draft in request.listings) {
      final listing = await createListing(draft);
      acceptedListings.add(listing.listingId);
    }
    final acceptedChats = <String>[];
    for (final chat in request.chats) {
      final message = await sendMessage(
        chat.listingId,
        MessageDraft(
          messageId: chat.messageId,
          senderId: chat.senderId ?? 'guest',
          senderName: chat.senderName,
          body: chat.body,
        ),
      );
      acceptedChats.add(message.messageId);
    }
    return MeshRelayResult(
      accepted: [...acceptedListings, ...acceptedChats],
      acceptedListings: acceptedListings,
      acceptedChats: acceptedChats,
      rejected: const [],
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }
}

/// Counts route picks so a widget test can prove the chat selects only once.
class CountingMeshEngine extends MeshEngine {
  CountingMeshEngine({
    required super.selfId,
    required super.transports,
  });

  int picks = 0;

  @override
  MeshRouteSelection? pickBestAvailable() {
    picks++;
    return super.pickBestAvailable();
  }
}

class FakeNearbyApi implements NearbyApi {
  @override
  Future<List<WeatherDay>> weather(double lat, double lon) async => [
    WeatherDay(DateTime(2026, 12, 21), 10, 28),
    WeatherDay(DateTime(2026, 12, 22), 70, 26),
    WeatherDay(DateTime(2026, 12, 23), 20, 27),
  ];

  @override
  Future<List<RecyclingPoint>> recyclers(
    double lat,
    double lon, {
    int radiusM = 8000,
  }) async => const [
    RecyclingPoint('Green Point', 17.4, 78.5, 1.2, [
      'paper',
      'plastic',
      'glass',
      'metal',
      'e-waste',
    ]),
  ];
}

ListingView _listing({
  required String id,
  String material = 'cardboard',
  String condition = 'reusable',
  int weightKg = 10,
  String note = '',
  String actorName = 'Asha',
  int messageCount = 0,
  int? createdAt,
}) {
  final ts = createdAt ?? DateTime.now().millisecondsSinceEpoch;
  return ListingView(
    listingId: id,
    lotId: 'lot-$id',
    material: material,
    condition: condition,
    weightKg: weightKg,
    note: note,
    actorName: actorName,
    ts: ts,
    createdAt: ts,
    updatedAt: ts,
    messageCount: messageCount,
  );
}

ChatMessageView _message({
  required String id,
  required String listingId,
  required String senderId,
  required String senderName,
  required String body,
}) {
  return ChatMessageView(
    messageId: id,
    listingId: listingId,
    senderId: senderId,
    senderName: senderName,
    body: body,
    ts: 1764000001000,
    createdAt: 1764000001000,
  );
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required FakeListingsRepository repository,
  ProfileStore? store,
  NearbyApi? nearby,
  MeshSync? meshSync,
  Size size = const Size(1000, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    CircuLoopMarketApp(
      repository: repository,
      pollInterval: null,
      profileStore: store ?? MemoryProfileStore(),
      nearbyApi: nearby ?? FakeNearbyApi(),
      meshSync: meshSync,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('market feed filters by search and material and clears filters', (
    tester,
  ) async {
    final laptop = _listing(
      id: 'listing-laptop',
      material: 'ewaste',
      condition: 'reusable',
      weightKg: 12,
      note: 'Old laptop and charger',
      actorName: 'Asha',
      messageCount: 1,
      createdAt: 1000,
    );
    final boxes = _listing(
      id: 'listing-boxes',
      material: 'cardboard',
      condition: 'repairable',
      weightKg: 25,
      note: 'Moving boxes',
      actorName: 'Ravi',
      createdAt: 2000,
    );
    final repository = FakeListingsRepository(listings: [laptop, boxes]);
    await _pumpApp(tester, repository: repository);

    expect(find.text('CircuLoop'), findsWidgets);
    expect(find.text('2 listings'), findsOneWidget);
    expect(find.text('37 kg'), findsOneWidget);
    expect(find.text('Old laptop and charger'), findsOneWidget);
    expect(find.text('Moving boxes'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search-field')), 'laptop');
    await tester.pumpAndSettle();
    expect(find.text('Old laptop and charger'), findsOneWidget);
    expect(find.text('Moving boxes'), findsNothing);
    expect(find.text('1 listing'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search-field')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('📦 Cardboard'));
    await tester.pumpAndSettle();
    expect(find.text('Moving boxes'), findsOneWidget);
    expect(find.text('Old laptop and charger'), findsNothing);

    await tester.enterText(find.byKey(const Key('search-field')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
    expect(find.text('Moving boxes'), findsNothing);

    await tester.tap(find.byKey(const Key('clear-filters-button')));
    await tester.pumpAndSettle();
    expect(find.text('Old laptop and charger'), findsOneWidget);
    expect(find.text('Moving boxes'), findsOneWidget);
    expect(find.text('No matches'), findsNothing);
  });

  testWidgets('opens listing details and chats from the detail sheet', (
    tester,
  ) async {
    final laptop = _listing(
      id: 'listing-laptop',
      material: 'ewaste',
      weightKg: 12,
      note: 'Old laptop and charger',
      actorName: 'Asha',
      messageCount: 1,
      createdAt: 1000,
    );
    final repository = FakeListingsRepository(
      listings: [laptop],
      messages: {
        laptop.listingId: [
          _message(
            id: 'seed-1',
            listingId: laptop.listingId,
            senderId: 'other',
            senderName: 'Asha',
            body: 'Can you hold it until Friday?',
          ),
        ],
      },
    );
    await _pumpApp(
      tester,
      repository: repository,
      size: const Size(420, 1200),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.byKey(const Key('listing-card-listing-laptop')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('listing-detail-sheet')), findsOneWidget);
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Old laptop and charger'), findsWidgets);
    expect(find.text('Message seller · 1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('detail-chat-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('listing-detail-sheet')), findsNothing);
    expect(find.text('Can you hold it until Friday?'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('message-input')),
      'Pickup at 5pm works.',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-message-button')));
    await tester.pumpAndSettle();

    expect(find.text('Pickup at 5pm works.'), findsOneWidget);
    expect(repository.messagesByListing[laptop.listingId], hasLength(2));
  });

  testWidgets('post form validates weight and saves my listing and name', (
    tester,
  ) async {
    final store = MemoryProfileStore(
      const MarketProfile(name: 'Ravi', senderId: 'web-test'),
    );
    final repository = FakeListingsRepository(
      listings: [
        _listing(
          id: 'seed',
          material: 'cardboard',
          weightKg: 5,
          note: 'Seed listing',
          createdAt: 1000,
        ),
      ],
    );
    await _pumpApp(
      tester,
      repository: repository,
      store: store,
      size: const Size(420, 1200),
    );

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('post-listing-button')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a whole weight above 0 kg.'), findsOneWidget);
    expect(repository.listings, hasLength(1));

    await tester.enterText(find.byKey(const Key('weight-field')), '25');
    await tester.enterText(find.byKey(const Key('note-field')), 'Moving boxes');
    await tester.tap(find.byKey(const Key('post-listing-button')));
    await tester.pumpAndSettle();

    expect(repository.listings, hasLength(2));
    expect(store.profile.name, 'Ravi');
    expect(
      store.profile.listingIds,
      contains(repository.listings.first.listingId),
    );
    expect(find.text('Moving boxes'), findsOneWidget);

    await tester.tap(find.text('My listings'));
    await tester.pumpAndSettle();
    expect(find.text('Your impact'), findsOneWidget);
    expect(find.text('Moving boxes'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('profile-name-field')),
      'Asha',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(store.profile.name, 'Asha');
  });

  testWidgets('failed chat message can be retried', (tester) async {
    final listing = _listing(id: 'listing-1', note: 'Boxes', createdAt: 1000);
    final repository = FakeListingsRepository(listings: [listing])
      ..failSendCount = 1;
    await _pumpApp(
      tester,
      repository: repository,
      size: const Size(420, 1200),
    );

    await tester.tap(find.byKey(const Key('listing-card-listing-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('detail-chat-button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('message-input')),
      'Pickup at 5?',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-message-button')));
    await tester.pumpAndSettle();

    expect(find.text('Pickup at 5?'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(
      repository.messagesByListing[listing.listingId] ?? const [],
      isEmpty,
    );

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsNothing);
    expect(repository.messagesByListing[listing.listingId], hasLength(1));
    expect(find.text('Pickup at 5?'), findsOneWidget);
  });

  testWidgets('chat picks the best mesh route once and pins sends to it', (
    tester,
  ) async {
    final listing = _listing(id: 'listing-1', note: 'Boxes', createdAt: 1000);
    final repository = FakeListingsRepository(listings: [listing]);
    final lan = FakeMeshTransport(
      id: 'lan',
      medium: MeshMedium.lan,
      speedRank: 100,
    );
    final cloud = FakeMeshTransport(
      id: 'serverpod',
      medium: MeshMedium.internet,
      speedRank: 80,
    );
    final engine = CountingMeshEngine(
      selfId: 'web-test',
      transports: [lan, cloud],
    );
    await engine.start();
    final meshSync = MeshSync(repository, engine: engine);
    addTearDown(() async {
      await meshSync.stopMesh();
      await engine.dispose();
      await lan.dispose();
      await cloud.dispose();
    });

    await _pumpApp(
      tester,
      repository: repository,
      meshSync: meshSync,
      size: const Size(420, 1200),
    );

    await tester.tap(find.byKey(const Key('listing-card-listing-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('detail-chat-button')));
    await tester.pumpAndSettle();

    // One selection at chat open; the highest-scoring transport wins.
    expect(engine.picks, 1);
    expect(find.text('via lan'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('message-input')),
      'Pickup at 5?',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-message-button')));
    await tester.pumpAndSettle();

    expect(lan.sent, hasLength(1));
    expect(cloud.sent, isEmpty);
    expect(engine.picks, 1);
    expect(
      meshSync.chats.map((chat) => chat.body),
      contains('Pickup at 5?'),
    );

    await tester.enterText(
      find.byKey(const Key('message-input')),
      'Works for me.',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-message-button')));
    await tester.pumpAndSettle();

    expect(lan.sent, hasLength(2));
    expect(cloud.sent, isEmpty);
    expect(engine.picks, 1);
    expect(
      meshSync.chats.map((chat) => chat.body),
      contains('Works for me.'),
    );

    // The pinned route fails; the chat must not silently rerank or fall back.
    lan.failSend = true;
    await tester.enterText(
      find.byKey(const Key('message-input')),
      'Still there?',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-message-button')));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    expect(cloud.sent, isEmpty);
    expect(engine.picks, 1);
    expect(
      meshSync.chats.map((chat) => chat.body),
      isNot(contains('Still there?')),
    );

    // Retrying while the route is down keeps the failure on the same route.
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    expect(cloud.sent, isEmpty);
    expect(engine.picks, 1);

    // Once the pinned route recovers, Retry succeeds without reselecting.
    lan.failSend = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsNothing);
    expect(lan.sent, hasLength(3));
    expect(cloud.sent, isEmpty);
    expect(engine.picks, 1);
    expect(
      meshSync.chats.map((chat) => chat.body),
      contains('Still there?'),
    );
  });

  testWidgets('sorts by weight and restores saved language and listings', (
    tester,
  ) async {
    final store = MemoryProfileStore(
      const MarketProfile(
        name: 'Asha',
        language: 1,
        senderId: 'web-saved',
        listingIds: {'heavy'},
      ),
    );
    final repository = FakeListingsRepository(
      listings: [
        _listing(id: 'light', weightKg: 5, note: 'Light note', createdAt: 3000),
        _listing(
          id: 'heavy',
          weightKg: 40,
          note: 'Heavy note',
          createdAt: 2000,
        ),
        _listing(id: 'mid', weightKg: 12, note: 'Mid note', createdAt: 1000),
      ],
    );
    await _pumpApp(
      tester,
      repository: repository,
      store: store,
      size: const Size(420, 2400),
    );

    expect(find.text('बाज़ार'), findsWidgets);

    await tester.tap(find.byKey(const Key('sort-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('सबसे भारी पहले'));
    await tester.pumpAndSettle();

    final heavyY = tester
        .getTopLeft(find.byKey(const Key('listing-card-heavy')))
        .dy;
    final midY = tester
        .getTopLeft(find.byKey(const Key('listing-card-mid')))
        .dy;
    final lightY = tester
        .getTopLeft(find.byKey(const Key('listing-card-light')))
        .dy;
    expect(heavyY, lessThan(midY));
    expect(midY, lessThan(lightY));

    await tester.tap(find.byIcon(Icons.sell_rounded));
    await tester.pumpAndSettle();
    expect(find.text('मेरी लिस्टिंग'), findsWidgets);
    expect(find.text('Heavy note'), findsOneWidget);
    expect(find.text('Light note'), findsNothing);
  });

  testWidgets('nearby tab renders weather and recycling points', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      repository: FakeListingsRepository(),
      size: const Size(420, 1400),
    );

    await tester.tap(find.byIcon(Icons.place_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Pickup weather'), findsOneWidget);
    expect(find.text('Green Point'), findsOneWidget);
    expect(find.byKey(const Key('nearby-refresh-button')), findsOneWidget);
  });
}
