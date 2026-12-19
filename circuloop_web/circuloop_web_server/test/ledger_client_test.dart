import 'dart:convert';

import 'package:circuloop_web_server/src/generated/protocol.dart';
import 'package:circuloop_web_server/src/listings/ledger_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

Map<String, dynamic> _listingJson({
  String listingId = '11111111-1111-4111-8111-111111111111',
  int messageCount = 0,
}) {
  return {
    'listingId': listingId,
    'lotId': '22222222-2222-4222-8222-222222222222',
    'material': 'ewaste',
    'condition': 'reusable',
    'weightKg': 12,
    'note': 'Old laptop and charger',
    'lat': '17.385044',
    'lon': '78.486671',
    'ownerId': 'generator:33333333-3333-4333-8333-333333333333',
    'actorName': 'Asha',
    'ts': 1764000000000,
    'createdAt': 1764000000100,
    'updatedAt': 1764000000200,
    'messageCount': messageCount,
    'lastMessageAt': messageCount == 0 ? null : 1764000001000,
  };
}

Map<String, dynamic> _messageJson({
  String messageId = '44444444-4444-4444-8444-444444444444',
}) {
  return {
    'messageId': messageId,
    'listingId': '11111111-1111-4111-8111-111111111111',
    'senderId': 'web-sender',
    'senderName': 'Ravi',
    'body': 'I can pick this up this evening.',
    'ts': 1764000001000,
    'createdAt': 1764000001100,
  };
}

void main() {
  test('listListings proxies to the ledger and maps fields', () async {
    final client = LedgerClient(
      baseUrl: 'http://ledger.test:8000',
      httpClient: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), 'http://ledger.test:8000/listings');
        return http.Response(
          jsonEncode({
            'listings': [_listingJson(messageCount: 2)],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final listings = await client.listListings();
    expect(listings, hasLength(1));
    expect(listings.single.listingId, '11111111-1111-4111-8111-111111111111');
    expect(listings.single.material, 'ewaste');
    expect(listings.single.weightKg, 12);
    expect(listings.single.note, 'Old laptop and charger');
    expect(listings.single.messageCount, 2);
    expect(listings.single.lastMessageAt, 1764000001000);
  });

  test('createListing posts only provided fields', () async {
    final client = LedgerClient(
      baseUrl: 'http://ledger.test:8000/',
      httpClient: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), 'http://ledger.test:8000/listings');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body, {
          'listingId': '11111111-1111-4111-8111-111111111111',
          'lotId': '22222222-2222-4222-8222-222222222222',
          'material': 'ewaste',
          'condition': 'reusable',
          'weightKg': 12,
          'note': 'Old laptop and charger',
        });
        return http.Response(
          jsonEncode(_listingJson()),
          201,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final listing = await client.createListing(
      ListingDraft(
        listingId: '11111111-1111-4111-8111-111111111111',
        lotId: '22222222-2222-4222-8222-222222222222',
        material: 'ewaste',
        condition: 'reusable',
        weightKg: 12,
        note: 'Old laptop and charger',
      ),
    );
    expect(listing.listingId, '11111111-1111-4111-8111-111111111111');
  });

  test('messages and sendMessage use per-listing endpoints', () async {
    final client = LedgerClient(
      baseUrl: 'http://ledger.test:8000',
      httpClient: MockClient((request) async {
        if (request.method == 'GET') {
          expect(
            request.url.path,
            '/listings/11111111-1111-4111-8111-111111111111/messages',
          );
          return http.Response(
            jsonEncode({
              'messages': [_messageJson()],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        expect(request.method, 'POST');
        expect(
          request.url.path,
          '/listings/11111111-1111-4111-8111-111111111111/messages',
        );
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body, {
          'messageId': '44444444-4444-4444-8444-444444444444',
          'senderId': 'web-sender',
          'senderName': 'Ravi',
          'body': 'I can pick this up this evening.',
        });
        return http.Response(
          jsonEncode(_messageJson()),
          201,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    const listingId = '11111111-1111-4111-8111-111111111111';
    final messages = await client.listMessages(listingId);
    expect(messages, hasLength(1));
    expect(messages.single.body, 'I can pick this up this evening.');

    final sent = await client.sendMessage(
      listingId,
      MessageDraft(
        messageId: '44444444-4444-4444-8444-444444444444',
        senderId: 'web-sender',
        senderName: 'Ravi',
        body: 'I can pick this up this evening.',
      ),
    );
    expect(sent.messageId, '44444444-4444-4444-8444-444444444444');
  });

  test('ledger validation errors become typed ApiException', () async {
    final client = LedgerClient(
      baseUrl: 'http://ledger.test:8000',
      httpClient: MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'bad_message',
            'detail': 'body must not be empty',
          }),
          400,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await expectLater(
      client.sendMessage(
        '11111111-1111-4111-8111-111111111111',
        MessageDraft(senderId: 'web-sender', body: '   '),
      ),
      throwsA(
        isA<ApiException>()
            .having((error) => error.code, 'code', 'bad_message')
            .having(
              (error) => error.message,
              'message',
              'body must not be empty',
            ),
      ),
    );
  });

  test('unreachable ledger becomes ledger_unreachable ApiException', () async {
    final client = LedgerClient(
      baseUrl: 'http://ledger.test:8000',
      httpClient: MockClient((request) async {
        throw http.ClientException('Connection refused', request.url);
      }),
    );

    await expectLater(
      client.listListings(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.code,
          'code',
          'ledger_unreachable',
        ),
      ),
    );
  });
}
