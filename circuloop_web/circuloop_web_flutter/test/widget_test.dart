// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:circuloop_web_client/circuloop_web_client.dart';
import 'package:circuloop_web/app.dart';
import 'package:circuloop_web/listings_repository.dart';

class FakeListingsRepository implements ListingsRepository {
  FakeListingsRepository({
    List<ListingView>? listings,
    Map<String, List<ChatMessageView>>? messages,
  }) : listings = listings ?? [],
       messagesByListing = messages ?? {};

  List<ListingView> listings;
  final Map<String, List<ChatMessageView>> messagesByListing;
  int _sequence = 0;

  @override
  Future<List<ListingView>> listListings() async =>
      List<ListingView>.unmodifiable(listings);

  @override
  Future<ListingView> createListing(ListingDraft draft) async {
    final now = 1764000005000 + _sequence++;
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
    final now = 1764000001000 + _sequence++;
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

ListingView _listing({
  required String id,
  required String material,
  required String condition,
  required int weightKg,
  required String note,
  required String actorName,
  int messageCount = 0,
}) {
  return ListingView(
    listingId: id,
    lotId: 'lot-$id',
    material: material,
    condition: condition,
    weightKg: weightKg,
    note: note,
    actorName: actorName,
    ts: 1764000000000,
    createdAt: 1764000000000,
    updatedAt: 1764000000000,
    messageCount: messageCount,
    lastMessageAt: messageCount == 0 ? null : 1764000001000,
  );
}

ChatMessageView _message({
  required String id,
  required String listingId,
  required String senderName,
  required String body,
}) {
  return ChatMessageView(
    messageId: id,
    listingId: listingId,
    senderId: 'seed-$senderName',
    senderName: senderName,
    body: body,
    ts: 1764000001000,
    createdAt: 1764000001000,
  );
}

void main() {
  testWidgets('shows listings and keeps a separate chat per listing', (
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
    );
    final boxes = _listing(
      id: 'listing-boxes',
      material: 'cardboard',
      condition: 'repairable',
      weightKg: 25,
      note: 'Moving boxes',
      actorName: 'Ravi',
      messageCount: 1,
    );
    final repository = FakeListingsRepository(
      listings: [laptop, boxes],
      messages: {
        laptop.listingId: [
          _message(
            id: 'message-laptop',
            listingId: laptop.listingId,
            senderName: 'Asha',
            body: 'Can you hold it until Friday?',
          ),
        ],
        boxes.listingId: [
          _message(
            id: 'message-boxes',
            listingId: boxes.listingId,
            senderName: 'Ravi',
            body: 'I can collect the boxes tomorrow.',
          ),
        ],
      },
    );

    await tester.pumpWidget(
      CircuLoopApp(repository: repository, pollInterval: null),
    );
    await tester.pumpAndSettle();

    expect(find.text('Listing board'), findsOneWidget);
    expect(find.text('2 listings available'), findsOneWidget);
    expect(find.text('Old laptop and charger'), findsOneWidget);
    expect(find.text('Moving boxes'), findsOneWidget);
    expect(find.text('12 kg'), findsOneWidget);
    expect(find.text('25 kg'), findsOneWidget);

    final boxesCard = find.byKey(const Key('listing-card-listing-boxes'));
    await tester.ensureVisible(boxesCard);
    await tester.pumpAndSettle();
    await tester.tap(boxesCard);
    await tester.pumpAndSettle();

    expect(find.text('Chat · Cardboard'), findsOneWidget);
    expect(
      find.text('I can collect the boxes tomorrow.'),
      findsOneWidget,
    );
    expect(find.text('Can you hold it until Friday?'), findsNothing);

    await tester.tap(find.byKey(const Key('chat-back-button')));
    await tester.pumpAndSettle();
    final laptopCard = find.byKey(const Key('listing-card-listing-laptop'));
    await tester.ensureVisible(laptopCard);
    await tester.pumpAndSettle();
    await tester.tap(laptopCard);
    await tester.pumpAndSettle();

    expect(find.text('Chat · E-waste'), findsOneWidget);
    expect(find.text('Can you hold it until Friday?'), findsOneWidget);
    expect(
      find.text('I can collect the boxes tomorrow.'),
      findsNothing,
    );
  });

  testWidgets('sends a chat message for the selected listing', (tester) async {
    final listing = _listing(
      id: 'listing-laptop',
      material: 'ewaste',
      condition: 'reusable',
      weightKg: 12,
      note: 'Old laptop and charger',
      actorName: 'Asha',
    );
    final repository = FakeListingsRepository(listings: [listing]);

    await tester.pumpWidget(
      CircuLoopApp(repository: repository, pollInterval: null),
    );
    await tester.pumpAndSettle();

    final laptopCard = find.byKey(const Key('listing-card-listing-laptop'));
    await tester.ensureVisible(laptopCard);
    await tester.pumpAndSettle();
    await tester.tap(laptopCard);
    await tester.pumpAndSettle();
    expect(find.text('No messages yet'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('sender-name-field')),
      'Ravi',
    );
    await tester.enterText(
      find.byKey(const Key('message-field')),
      'I can pick this up at 5pm.',
    );
    await tester.tap(find.byKey(const Key('send-message-button')));
    await tester.pumpAndSettle();

    expect(find.text('I can pick this up at 5pm.'), findsOneWidget);
    expect(find.text('Ravi'), findsWidgets);
    expect(repository.messagesByListing[listing.listingId], hasLength(1));
    expect(
      repository.messagesByListing[listing.listingId]!.single.body,
      'I can pick this up at 5pm.',
    );
  });

  testWidgets('posts a listing to the board', (tester) async {
    final repository = FakeListingsRepository();

    await tester.pumpWidget(
      CircuLoopApp(repository: repository, pollInterval: null),
    );
    await tester.pumpAndSettle();
    expect(find.text('No listings on the board yet'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('weight-field')), '25');
    await tester.enterText(
      find.byKey(const Key('actor-field')),
      'Asha',
    );
    await tester.enterText(
      find.byKey(const Key('note-field')),
      'Stack of flattened boxes for pickup',
    );
    await tester.tap(find.byKey(const Key('post-listing-button')));
    await tester.pumpAndSettle();

    expect(repository.listings, hasLength(1));
    expect(repository.listings.single.weightKg, 25);
    expect(repository.listings.single.material, 'pet_plastic');
    expect(
      repository.listings.single.note,
      'Stack of flattened boxes for pickup',
    );
    expect(find.text('Stack of flattened boxes for pickup'), findsOneWidget);
    expect(find.text('25 kg'), findsOneWidget);
    expect(find.text('1 listing available'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
