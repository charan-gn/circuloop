import 'package:circuloop_web_client/circuloop_web_client.dart';

/// Listing and per-listing chat operations used by the Flutter UI.
///
/// The production implementation talks to the Serverpod API, which proxies to
/// the CircuLoop ledger. Tests can provide an in-memory implementation.
abstract interface class ListingsRepository {
  Future<List<ListingView>> listListings();

  Future<ListingView> createListing(ListingDraft draft);

  Future<List<ChatMessageView>> listMessages(String listingId);

  Future<ChatMessageView> sendMessage(
    String listingId,
    MessageDraft draft,
  );

  Future<MeshFeedView> meshFeed({int since = 0, int limit = 100});

  Future<MeshRelayResult> relayMesh(MeshRelayRequest request);
}

/// [ListingsRepository] backed by the generated Serverpod client.
class ServerpodListingsRepository implements ListingsRepository {
  ServerpodListingsRepository(this._client);

  final Client _client;

  @override
  Future<List<ListingView>> listListings() => _client.listings.list();

  @override
  Future<ListingView> createListing(ListingDraft draft) =>
      _client.listings.create(draft);

  @override
  Future<List<ChatMessageView>> listMessages(String listingId) async {
    final thread = await _client.listings.messages(listingId);
    return thread.messages;
  }

  @override
  Future<ChatMessageView> sendMessage(
    String listingId,
    MessageDraft draft,
  ) => _client.listings.sendMessage(listingId, draft);

  @override
  Future<MeshFeedView> meshFeed({int since = 0, int limit = 100}) =>
      _client.mesh.feed(since: since, limit: limit);

  @override
  Future<MeshRelayResult> relayMesh(MeshRelayRequest request) =>
      _client.mesh.relay(request);
}

/// Converts an exception from the Serverpod client into a short user message.
String describeAppError(Object error) {
  if (error is ApiException) {
    final message = error.message.trim();
    if (message.isNotEmpty) return message;
    return 'The request failed (${error.code}).';
  }
  if (error is ServerpodClientNetworkException) {
    return 'Cannot reach the CircuLoop Serverpod API. Check that the server is running and try again.';
  }
  if (error is ServerpodClientHttpException) {
    return 'The server returned an error (${error.statusCode}). Please try again.';
  }
  if (error is ServerpodClientException) {
    return 'Something went wrong while talking to the server. Please try again.';
  }
  return 'Something went wrong. Please try again.';
}
