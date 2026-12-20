import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../generated/protocol.dart';

/// HTTP client for the existing Python ledger service.
///
/// Serverpod owns the Flutter-facing API and proxies listing and chat calls to
/// the ledger, keeping the ledger's SQLite database as the single source of
/// truth shared with the offline mesh relay.
class LedgerClient {
  LedgerClient({
    required String baseUrl,
    http.Client? httpClient,
  }) : _baseUri = _parseBaseUrl(baseUrl),
       _http = httpClient ?? http.Client();

  factory LedgerClient.fromEnvironment({http.Client? httpClient}) {
    final configured = Platform.environment['CIRCULOOP_LEDGER_URL']?.trim();
    final baseUrl = configured == null || configured.isEmpty
        ? 'http://127.0.0.1:8000'
        : configured;
    return LedgerClient(baseUrl: baseUrl, httpClient: httpClient);
  }

  static const Duration _requestTimeout = Duration(seconds: 10);

  final Uri _baseUri;
  final http.Client _http;

  static Uri _parseBaseUrl(String baseUrl) {
    final trimmed = baseUrl.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(baseUrl, 'baseUrl', 'must not be empty');
    }
    final parsed = Uri.tryParse(trimmed);
    if (parsed == null || !parsed.hasScheme || parsed.host.isEmpty) {
      throw ArgumentError.value(
        baseUrl,
        'baseUrl',
        'must be an absolute URL',
      );
    }
    return parsed;
  }

  Uri _endpoint(String path) {
    final basePath = _baseUri.path.endsWith('/')
        ? _baseUri.path
        : '${_baseUri.path}/';
    final relative = path.startsWith('/') ? path.substring(1) : path;
    return _baseUri.replace(path: '$basePath$relative');
  }

  Future<List<ListingView>> listListings() async {
    final body = await _requestJson('GET', '/listings');
    final raw = body['listings'];
    if (raw is! List) {
      throw ApiException(
        code: 'bad_ledger_response',
        message: 'Ledger returned an unexpected listings response.',
      );
    }
    return raw
        .map(
          (item) => _listingView(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList(growable: false);
  }

  Future<ListingView> createListing(ListingDraft draft) async {
    final payload = _listingDraftPayload(draft);
    final body = await _requestJson('POST', '/listings', body: payload);
    return _listingView(body);
  }

  Map<String, dynamic> _listingDraftPayload(ListingDraft draft) {
    final payload = <String, dynamic>{
      'material': draft.material,
      'condition': draft.condition,
      'weightKg': draft.weightKg,
    };
    void addIfPresent(String key, Object? value) {
      if (value != null) payload[key] = value;
    }

    addIfPresent('listingId', draft.listingId);
    addIfPresent('lotId', draft.lotId);
    addIfPresent('note', draft.note);
    addIfPresent('lat', draft.lat);
    addIfPresent('lon', draft.lon);
    addIfPresent('ownerId', draft.ownerId);
    addIfPresent('actorName', draft.actorName);
    addIfPresent('ts', draft.ts);
    return payload;
  }

  Future<List<ChatMessageView>> listMessages(String listingId) async {
    final encoded = Uri.encodeComponent(listingId);
    final body = await _requestJson('GET', '/listings/$encoded/messages');
    final raw = body['messages'];
    if (raw is! List) {
      throw ApiException(
        code: 'bad_ledger_response',
        message: 'Ledger returned an unexpected messages response.',
      );
    }
    return raw
        .map(
          (item) => _chatMessageView(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList(growable: false);
  }

  Future<ChatMessageView> sendMessage(
    String listingId,
    MessageDraft draft,
  ) async {
    final payload = <String, dynamic>{
      'senderId': draft.senderId,
      'body': draft.body,
    };
    if (draft.messageId != null) {
      payload['messageId'] = draft.messageId;
    }
    final senderName = draft.senderName?.trim();
    if (senderName != null && senderName.isNotEmpty) {
      payload['senderName'] = senderName;
    }

    final encoded = Uri.encodeComponent(listingId);
    final body = await _requestJson(
      'POST',
      '/listings/$encoded/messages',
      body: payload,
    );
    return _chatMessageView(body);
  }

  Future<MeshFeedView> fetchMeshFeed({int since = 0, int limit = 100}) async {
    final body = await _requestJson(
      'GET',
      '/mesh/feed',
      queryParameters: {'since': '$since', 'limit': '$limit'},
    );
    final rawListings = body['listings'];
    final rawChats = body['chats'];
    if (rawListings is! List || rawChats is! List) {
      throw ApiException(
        code: 'bad_ledger_response',
        message: 'Ledger returned an unexpected mesh feed response.',
      );
    }
    return MeshFeedView(
      updatedAt: _requiredInt(body, 'updatedAt'),
      serverTime: _requiredInt(body, 'serverTime'),
      listings: rawListings
          .map((item) => _listingView(_requiredMap(item, 'listing')))
          .toList(growable: false),
      chats: rawChats
          .map((item) => _chatMessageView(_requiredMap(item, 'chat')))
          .toList(growable: false),
    );
  }

  Future<MeshRelayResult> relayMesh(MeshRelayRequest request) async {
    final payload = <String, dynamic>{
      'listings': [
        for (final listing in request.listings) _listingDraftPayload(listing),
      ],
      'chats': [for (final chat in request.chats) _meshChatPayload(chat)],
    };
    final body = await _requestJson('POST', '/mesh/relay', body: payload);
    final rawRejected = body['rejected'];
    if (rawRejected is! List) {
      throw ApiException(
        code: 'bad_ledger_response',
        message: 'Ledger returned an unexpected mesh relay response.',
      );
    }
    final rejected = rawRejected.map((item) {
      final map = _requiredMap(item, 'rejected');
      final rawId = map['id'];
      return MeshRelayRejection(
        id: rawId == null ? null : '$rawId',
        kind: _requiredString(map, 'kind'),
        error: _requiredString(map, 'error'),
        detail: _requiredString(map, 'detail'),
      );
    }).toList(growable: false);
    return MeshRelayResult(
      accepted: _requiredStringList(body, 'accepted'),
      acceptedListings: _requiredStringList(body, 'acceptedListings'),
      acceptedChats: _requiredStringList(body, 'acceptedChats'),
      rejected: rejected,
      updatedAt: _requiredInt(body, 'updatedAt'),
    );
  }

  Map<String, dynamic> _meshChatPayload(MeshChatDraft chat) {
    final payload = <String, dynamic>{
      'listingId': chat.listingId,
      'body': chat.body,
    };
    void addIfPresent(String key, Object? value) {
      if (value != null) payload[key] = value;
    }

    addIfPresent('messageId', chat.messageId);
    addIfPresent('senderId', chat.senderId);
    addIfPresent('senderName', chat.senderName);
    addIfPresent('ts', chat.ts);
    return payload;
  }

  Future<Map<String, dynamic>> _requestJson(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    final base = _endpoint(path);
    final uri = queryParameters == null || queryParameters.isEmpty
        ? base
        : base.replace(queryParameters: queryParameters);
    final headers = <String, String>{'accept': 'application/json'};
    if (body != null) {
      headers['content-type'] = 'application/json';
    }

    late http.Response response;
    try {
      final request = switch (method) {
        'GET' => _http.get(uri, headers: headers),
        'POST' => _http.post(
          uri,
          headers: headers,
          body: jsonEncode(body),
        ),
        _ => throw ArgumentError.value(method, 'method'),
      };
      response = await request.timeout(_requestTimeout);
    } on TimeoutException {
      throw ApiException(
        code: 'ledger_unreachable',
        message: 'The CircuLoop ledger timed out. Check that it is running.',
      );
    } on IOException catch (error) {
      throw ApiException(
        code: 'ledger_unreachable',
        message:
            'The CircuLoop ledger is unreachable at $_baseUri. '
            'Start tools/ledger.sh and retry. ($error)',
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        code: 'ledger_unreachable',
        message:
            'The CircuLoop ledger is unreachable at $_baseUri. '
            'Start tools/ledger.sh and retry. ($error)',
      );
    }

    final text = response.bodyBytes.isEmpty
        ? ''
        : utf8.decode(response.bodyBytes);
    Object? decoded;
    if (text.isNotEmpty) {
      try {
        decoded = jsonDecode(text);
      } on FormatException {
        decoded = null;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      var code = 'ledger_error';
      var message = 'Ledger request failed (${response.statusCode}).';
      if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);
        final rawCode = map['error'];
        final rawDetail = map['detail'];
        if (rawCode is String && rawCode.isNotEmpty) {
          code = rawCode;
        }
        if (rawDetail is String && rawDetail.isNotEmpty) {
          message = rawDetail;
        }
      }
      throw ApiException(code: code, message: message);
    }

    if (decoded is! Map) {
      throw ApiException(
        code: 'bad_ledger_response',
        message: 'Ledger returned an unexpected response.',
      );
    }
    return Map<String, dynamic>.from(decoded);
  }

  ListingView _listingView(Map<String, dynamic> json) {
    return ListingView(
      listingId: _requiredString(json, 'listingId'),
      lotId: _requiredString(json, 'lotId'),
      material: _requiredString(json, 'material'),
      condition: _requiredString(json, 'condition'),
      weightKg: _requiredInt(json, 'weightKg'),
      note: _optionalString(json, 'note'),
      lat: _optionalString(json, 'lat'),
      lon: _optionalString(json, 'lon'),
      ownerId: _optionalString(json, 'ownerId'),
      actorName: _optionalString(json, 'actorName'),
      ts: _requiredInt(json, 'ts'),
      createdAt: _requiredInt(json, 'createdAt'),
      updatedAt: _requiredInt(json, 'updatedAt'),
      messageCount: _requiredInt(json, 'messageCount'),
      lastMessageAt: _optionalInt(json, 'lastMessageAt'),
    );
  }

  ChatMessageView _chatMessageView(Map<String, dynamic> json) {
    return ChatMessageView(
      messageId: _requiredString(json, 'messageId'),
      listingId: _requiredString(json, 'listingId'),
      senderId: _requiredString(json, 'senderId'),
      senderName: _requiredString(json, 'senderName'),
      body: _requiredString(json, 'body'),
      ts: _requiredInt(json, 'ts'),
      createdAt: _requiredInt(json, 'createdAt'),
    );
  }

  Map<String, dynamic> _requiredMap(Object? value, String label) {
    if (value is Map) return Map<String, dynamic>.from(value);
    throw ApiException(
      code: 'bad_ledger_response',
      message: 'Ledger returned an invalid $label entry.',
    );
  }

  List<String> _requiredStringList(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! List) {
      throw ApiException(
        code: 'bad_ledger_response',
        message: 'Ledger response is missing "$key".',
      );
    }
    final result = <String>[];
    for (final item in value) {
      if (item is! String) {
        throw ApiException(
          code: 'bad_ledger_response',
          message: 'Ledger response "$key" must contain strings.',
        );
      }
      result.add(item);
    }
    return result;
  }

  String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String) return value;
    throw ApiException(
      code: 'bad_ledger_response',
      message: 'Ledger response is missing "$key".',
    );
  }

  int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is num) return value.toInt();
    throw ApiException(
      code: 'bad_ledger_response',
      message: 'Ledger response is missing "$key".',
    );
  }

  String? _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    return value is String ? value : null;
  }

  int? _optionalInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    return value is num ? value.toInt() : null;
  }
}
