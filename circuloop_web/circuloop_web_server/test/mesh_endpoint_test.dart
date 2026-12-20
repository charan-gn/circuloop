import 'dart:convert';

import 'package:circuloop_web_server/src/generated/protocol.dart';
import 'package:circuloop_web_server/src/listings/ledger_client.dart';
import 'package:circuloop_web_server/src/mesh/mesh_endpoint.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

class _TestSession implements Session {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _listingJson() {
  return {
    'listingId': '11111111-1111-4111-8111-111111111111',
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
    'messageCount': 1,
    'lastMessageAt': 1764000001000,
  };
}

Map<String, dynamic> _messageJson() {
  return {
    'messageId': '44444444-4444-4444-8444-444444444444',
    'listingId': '11111111-1111-4111-8111-111111111111',
    'senderId': 'web-sender',
    'senderName': 'Ravi',
    'body': 'I can pick this up this evening.',
    'ts': 1764000001000,
    'createdAt': 1764000001100,
  };
}

void main() {
  test('feed proxies cursor and limit to the ledger mesh feed', () async {
    final endpoint = MeshEndpoint(
      ledger: LedgerClient(
        baseUrl: 'http://ledger.test:8000',
        httpClient: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/mesh/feed');
          expect(request.url.queryParameters, {
            'since': '123',
            'limit': '25',
          });
          return http.Response(
            jsonEncode({
              'updatedAt': 456,
              'serverTime': 789,
              'listings': [_listingJson()],
              'chats': [_messageJson()],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );

    final feed = await endpoint.feed(_TestSession(), since: 123, limit: 25);
    expect(feed.updatedAt, 456);
    expect(feed.serverTime, 789);
    expect(feed.listings.single.listingId, _listingJson()['listingId']);
    expect(feed.chats.single.messageId, _messageJson()['messageId']);
  });

  test('feed defaults to since 0 and limit 100', () async {
    final endpoint = MeshEndpoint(
      ledger: LedgerClient(
        baseUrl: 'http://ledger.test:8000',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/mesh/feed');
          expect(request.url.queryParameters, {
            'since': '0',
            'limit': '100',
          });
          return http.Response(
            jsonEncode({
              'updatedAt': 0,
              'serverTime': 1,
              'listings': <Object>[],
              'chats': <Object>[],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );

    final feed = await endpoint.feed(_TestSession());
    expect(feed.listings, isEmpty);
    expect(feed.chats, isEmpty);
  });

  test('relay forwards drafts and returns rejections', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final endpoint = MeshEndpoint(
      ledger: LedgerClient(
        baseUrl: 'http://ledger.test:8000',
        httpClient: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/mesh/relay');
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final listings = body['listings'] as List<dynamic>;
          final chats = body['chats'] as List<dynamic>;
          expect(listings, [
            {
              'listingId': '11111111-1111-4111-8111-111111111111',
              'material': 'ewaste',
              'condition': 'reusable',
              'weightKg': 12,
              'ts': 1764000000000,
            },
          ]);
          expect(chats, [
            {
              'messageId': '44444444-4444-4444-8444-444444444444',
              'listingId': '11111111-1111-4111-8111-111111111111',
              'senderId': 'mesher',
              'senderName': 'Ravi',
              'body': 'Pickup confirmed.',
              'ts': 1764000001000,
            },
          ]);
          return http.Response(
            jsonEncode({
              'accepted': ['listing-1', 'message-1'],
              'acceptedListings': ['listing-1'],
              'acceptedChats': ['message-1'],
              'rejected': [
                {
                  'id': 'bad-1',
                  'kind': 'listing',
                  'error': 'bad_listing',
                  'detail': 'unknown material',
                },
              ],
              'updatedAt': now,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );

    final result = await endpoint.relay(
      _TestSession(),
      MeshRelayRequest(
        listings: [
          ListingDraft(
            listingId: '11111111-1111-4111-8111-111111111111',
            material: 'ewaste',
            condition: 'reusable',
            weightKg: 12,
            ts: 1764000000000,
          ),
        ],
        chats: [
          MeshChatDraft(
            messageId: '44444444-4444-4444-8444-444444444444',
            listingId: '11111111-1111-4111-8111-111111111111',
            senderId: 'mesher',
            senderName: 'Ravi',
            body: 'Pickup confirmed.',
            ts: 1764000001000,
          ),
        ],
      ),
    );

    expect(result.accepted, ['listing-1', 'message-1']);
    expect(result.acceptedListings, ['listing-1']);
    expect(result.acceptedChats, ['message-1']);
    expect(result.updatedAt, now);
    expect(result.rejected.single.kind, 'listing');
    expect(result.rejected.single.error, 'bad_listing');
    expect(result.rejected.single.detail, 'unknown material');
  });

  test('ledger validation errors surface as typed ApiException', () async {
    final endpoint = MeshEndpoint(
      ledger: LedgerClient(
        baseUrl: 'http://ledger.test:8000',
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'error': 'bad_request',
              'detail': 'since must be zero or positive',
            }),
            400,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );

    await expectLater(
      endpoint.feed(_TestSession(), since: -1),
      throwsA(
        isA<ApiException>()
            .having((error) => error.code, 'code', 'bad_request')
            .having(
              (error) => error.message,
              'message',
              'since must be zero or positive',
            ),
      ),
    );
  });
}
