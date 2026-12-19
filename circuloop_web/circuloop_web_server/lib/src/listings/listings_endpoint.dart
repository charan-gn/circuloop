import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'ledger_client.dart';

/// Flutter-facing listing board and per-listing chat endpoints.
///
/// Listings and messages are persisted by the Python ledger and relayed across
/// the mesh by connected devices. Serverpod proxies these calls to the ledger
/// so the web app and mesh share one source of truth.
class ListingsEndpoint extends Endpoint {
  ListingsEndpoint({LedgerClient? ledger})
    : _ledger = ledger ?? LedgerClient.fromEnvironment();

  final LedgerClient _ledger;

  Future<List<ListingView>> list(Session session) {
    return _ledger.listListings();
  }

  Future<ListingView> create(Session session, ListingDraft draft) {
    return _ledger.createListing(draft);
  }

  Future<ChatThreadView> messages(Session session, String listingId) async {
    final messages = await _ledger.listMessages(listingId);
    return ChatThreadView(listingId: listingId, messages: messages);
  }

  Future<ChatMessageView> sendMessage(
    Session session,
    String listingId,
    MessageDraft draft,
  ) {
    return _ledger.sendMessage(listingId, draft);
  }
}
