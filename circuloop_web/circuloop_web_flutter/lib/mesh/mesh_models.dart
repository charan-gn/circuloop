import 'dart:collection';
import 'dart:convert';

import 'package:circuloop_web_client/circuloop_web_client.dart';

/// Compact mesh envelope kinds shared with the Android relay experiment.
///
/// The main Flutter app carries marketplace listings and chats (`C`) and
/// acknowledgements (`A`). The wire format is the same v2 envelope the legacy
/// Android Nearby/SMS transports parse, so any future native bridge is
/// automatically wire-compatible.
enum MeshKind {
  content('C'),
  ack('A');

  const MeshKind(this.code);

  final String code;

  static MeshKind? fromCode(Object? code) {
    return switch (code) {
      'C' || 'CONTENT' => MeshKind.content,
      'A' || 'ACK' => MeshKind.ack,
      _ => null,
    };
  }
}

/// A listing or chat item carried by the mesh.
sealed class MeshContent {
  const MeshContent();

  String get id;

  int get ts;

  /// Compact wire JSON used on bandwidth-constrained media such as SMS/LAN.
  Map<String, dynamic> toJson();

  /// Expanded JSON shaped like the ledger `/mesh/relay` request entries.
  Map<String, dynamic> toLedgerJson();

  ListingDraft toListingDraft();

  factory MeshContent.fromJson(Map<String, dynamic> json) {
    final kind = json['k'];
    if (kind == 'L' ||
        kind == 'LISTING' ||
        json.containsKey('material') ||
        json.containsKey('listingId')) {
      return MeshListing.fromJson(json);
    }
    if (kind == 'M' ||
        kind == 'CHAT' ||
        json.containsKey('body') ||
        json.containsKey('messageId')) {
      return MeshChat.fromJson(json);
    }
    throw const FormatException('Unknown mesh content');
  }
}

/// A marketplace listing on the mesh.
final class MeshListing extends MeshContent {
  const MeshListing({
    required this.listingId,
    this.lotId,
    required this.material,
    required this.condition,
    required this.weightKg,
    this.note,
    this.lat,
    this.lon,
    this.ownerId,
    this.actorName,
    required this.ts,
  });

  final String listingId;
  final String? lotId;
  final String material;
  final String condition;
  final int weightKg;
  final String? note;
  final String? lat;
  final String? lon;
  final String? ownerId;
  final String? actorName;

  @override
  final int ts;

  @override
  String get id => listingId;

  factory MeshListing.fromListingView(ListingView view) {
    return MeshListing(
      listingId: view.listingId,
      lotId: view.lotId,
      material: view.material,
      condition: view.condition,
      weightKg: view.weightKg,
      note: view.note,
      lat: view.lat,
      lon: view.lon,
      ownerId: view.ownerId,
      actorName: view.actorName,
      ts: view.ts,
    );
  }

  factory MeshListing.fromDraft(ListingDraft draft, {String? id, int? ts}) {
    return MeshListing(
      listingId: id ?? draft.listingId ?? const Uuid().v4(),
      lotId: draft.lotId,
      material: draft.material,
      condition: draft.condition,
      weightKg: draft.weightKg,
      note: draft.note,
      lat: draft.lat,
      lon: draft.lon,
      ownerId: draft.ownerId,
      actorName: draft.actorName,
      ts: ts ?? draft.ts ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  factory MeshListing.fromJson(Map<String, dynamic> json) {
    final compact = json.containsKey('k');
    String? text(String compactKey, String longKey) {
      final value = compact ? json[compactKey] : json[longKey];
      if (value == null) return null;
      if (value is! String) {
        throw const FormatException('Mesh listing text field is not a string');
      }
      return value.isEmpty ? null : value;
    }

    final listingId = text('id', 'listingId');
    final material = text('m', 'material');
    final condition = text('c', 'condition');
    final weight = compact ? json['w'] : json['weightKg'];
    final rawTs = compact ? json['t'] : json['ts'];
    if (listingId == null ||
        material == null ||
        condition == null ||
        weight is! int ||
        weight <= 0 ||
        rawTs is! int ||
        rawTs <= 0) {
      throw const FormatException('Invalid mesh listing');
    }
    final lat = text('la', 'lat');
    final lon = text('lo', 'lon');
    if ((lat == null) != (lon == null)) {
      throw const FormatException('Mesh listing coordinates must be paired');
    }
    return MeshListing(
      listingId: listingId,
      lotId: text('lot', 'lotId'),
      material: material,
      condition: condition,
      weightKg: weight,
      note: text('n', 'note'),
      lat: lat,
      lon: lon,
      ownerId: text('o', 'ownerId'),
      actorName: text('an', 'actorName'),
      ts: rawTs,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'k': 'L',
      'id': listingId,
      if (lotId != null && lotId!.isNotEmpty) 'lot': lotId,
      'm': material,
      'c': condition,
      'w': weightKg,
      if (note != null) 'n': note,
      if (lat != null && lon != null) ...{'la': lat, 'lo': lon},
      if (ownerId != null) 'o': ownerId,
      if (actorName != null) 'an': actorName,
      't': ts,
    };
  }

  @override
  Map<String, dynamic> toLedgerJson() {
    return <String, dynamic>{
      'listingId': listingId,
      if (lotId != null && lotId!.isNotEmpty) 'lotId': lotId,
      'material': material,
      'condition': condition,
      'weightKg': weightKg,
      if (note != null) 'note': note,
      if (lat != null && lon != null) ...{'lat': lat, 'lon': lon},
      if (ownerId != null) 'ownerId': ownerId,
      if (actorName != null) 'actorName': actorName,
      'ts': ts,
    };
  }

  @override
  ListingDraft toListingDraft() {
    return ListingDraft(
      listingId: listingId,
      lotId: lotId,
      material: material,
      condition: condition,
      weightKg: weightKg,
      note: note,
      lat: lat,
      lon: lon,
      ownerId: ownerId,
      actorName: actorName,
      ts: ts,
    );
  }

  ListingView toListingView({
    int? createdAt,
    int? updatedAt,
    int? messageCount,
    int? lastMessageAt,
  }) {
    return ListingView(
      listingId: listingId,
      lotId: lotId ?? listingId,
      material: material,
      condition: condition,
      weightKg: weightKg,
      note: note,
      lat: lat,
      lon: lon,
      ownerId: ownerId,
      actorName: actorName,
      ts: ts,
      createdAt: createdAt ?? ts,
      updatedAt: updatedAt ?? createdAt ?? ts,
      messageCount: messageCount ?? 0,
      lastMessageAt: lastMessageAt,
    );
  }
}

/// A per-listing chat message on the mesh.
final class MeshChat extends MeshContent {
  const MeshChat({
    required this.messageId,
    required this.listingId,
    this.senderId,
    this.senderName,
    required this.body,
    required this.ts,
  });

  final String messageId;
  final String listingId;
  final String? senderId;
  final String? senderName;
  final String body;

  @override
  final int ts;

  @override
  String get id => messageId;

  factory MeshChat.fromChatMessageView(ChatMessageView view) {
    return MeshChat(
      messageId: view.messageId,
      listingId: view.listingId,
      senderId: view.senderId,
      senderName: view.senderName,
      body: view.body,
      ts: view.ts,
    );
  }

  factory MeshChat.fromDraft(
    MeshChatDraft draft, {
    String? id,
    int? ts,
  }) {
    return MeshChat(
      messageId: id ?? draft.messageId ?? const Uuid().v4(),
      listingId: draft.listingId,
      senderId: draft.senderId,
      senderName: draft.senderName,
      body: draft.body,
      ts: ts ?? draft.ts ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  factory MeshChat.fromJson(Map<String, dynamic> json) {
    final compact = json.containsKey('k');
    String? text(String compactKey, String longKey) {
      final value = compact ? json[compactKey] : json[longKey];
      if (value == null) return null;
      if (value is! String) {
        throw const FormatException('Mesh chat text field is not a string');
      }
      return value.isEmpty ? null : value;
    }

    final messageId = text('id', 'messageId');
    final listingId = text('l', 'listingId');
    final body = text('b', 'body');
    final rawTs = compact ? json['t'] : json['ts'];
    if (messageId == null ||
        listingId == null ||
        body == null ||
        rawTs is! int ||
        rawTs <= 0) {
      throw const FormatException('Invalid mesh chat');
    }
    final senderId = text('s', 'senderId');
    return MeshChat(
      messageId: messageId,
      listingId: listingId,
      senderId: senderId ?? 'guest',
      senderName: text('sn', 'senderName') ?? senderId ?? 'guest',
      body: body,
      ts: rawTs,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'k': 'M',
      'id': messageId,
      'l': listingId,
      's': senderId,
      'sn': senderName,
      'b': body,
      't': ts,
    };
  }

  @override
  Map<String, dynamic> toLedgerJson() {
    return <String, dynamic>{
      'messageId': messageId,
      'listingId': listingId,
      'senderId': senderId,
      'senderName': senderName,
      'body': body,
      'ts': ts,
    };
  }

  @override
  ListingDraft toListingDraft() {
    throw StateError('A mesh chat is not a listing draft');
  }

  MeshChatDraft toChatDraft() {
    return MeshChatDraft(
      messageId: messageId,
      listingId: listingId,
      senderId: senderId,
      senderName: senderName,
      body: body,
      ts: ts,
    );
  }

  ChatMessageView toChatMessageView({int? createdAt}) {
    final sender = senderId ?? 'guest';
    return ChatMessageView(
      messageId: messageId,
      listingId: listingId,
      senderId: sender,
      senderName: senderName ?? sender,
      body: body,
      ts: ts,
      createdAt: createdAt ?? ts,
    );
  }
}

/// One relayable batch of mesh content (or acknowledgement).
final class MeshEnvelope {
  MeshEnvelope({
    required this.kind,
    required this.envelopeId,
    required this.senderId,
    required this.sentAt,
    required this.ttl,
    List<MeshContent> contents = const <MeshContent>[],
    List<String> ackedContentIds = const <String>[],
  }) : contents = List<MeshContent>.unmodifiable(contents),
       ackedContentIds = List<String>.unmodifiable(ackedContentIds);

  final MeshKind kind;
  final String envelopeId;
  final String senderId;
  final int sentAt;
  final int ttl;
  final List<MeshContent> contents;
  final List<String> ackedContentIds;

  factory MeshEnvelope.content({
    required String senderId,
    required List<MeshContent> contents,
    String? envelopeId,
    int? sentAt,
    int ttl = defaultTtl,
  }) {
    return MeshEnvelope(
      kind: MeshKind.content,
      envelopeId: envelopeId ?? const Uuid().v4(),
      senderId: senderId,
      sentAt: sentAt ?? DateTime.now().millisecondsSinceEpoch,
      ttl: ttl,
      contents: contents,
    );
  }

  factory MeshEnvelope.ack({
    required String senderId,
    required Iterable<String> contentIds,
    String? envelopeId,
    int? sentAt,
    int ttl = defaultTtl,
  }) {
    return MeshEnvelope(
      kind: MeshKind.ack,
      envelopeId: envelopeId ?? const Uuid().v4(),
      senderId: senderId,
      sentAt: sentAt ?? DateTime.now().millisecondsSinceEpoch,
      ttl: ttl,
      ackedContentIds: contentIds.toList(growable: false),
    );
  }

  static const int version = 2;
  static const int defaultTtl = 6;

  MeshEnvelope withTtl(int value) {
    return MeshEnvelope(
      kind: kind,
      envelopeId: envelopeId,
      senderId: senderId,
      sentAt: sentAt,
      ttl: value,
      contents: contents,
      ackedContentIds: ackedContentIds,
    );
  }

  MeshEnvelope copyWith({
    String? envelopeId,
    int? ttl,
    List<MeshContent>? contents,
    List<String>? ackedContentIds,
  }) {
    return MeshEnvelope(
      kind: kind,
      envelopeId: envelopeId ?? this.envelopeId,
      senderId: senderId,
      sentAt: sentAt,
      ttl: ttl ?? this.ttl,
      contents: contents ?? this.contents,
      ackedContentIds: ackedContentIds ?? this.ackedContentIds,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'v': version,
      'k': kind.code,
      'id': envelopeId,
      's': senderId,
      't': sentAt,
      'ttl': ttl,
      if (contents.isNotEmpty)
        'c': [for (final item in contents) item.toJson()],
      if (ackedContentIds.isNotEmpty) 'ac': ackedContentIds,
    };
  }

  String encode() => jsonEncode(toJson());

  int get byteLength => utf8.encode(encode()).length;

  static MeshEnvelope? tryParse(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map) return null;
      return fromJson(Map<String, dynamic>.from(decoded));
    } on FormatException {
      return null;
    }
  }

  static MeshEnvelope? fromJson(Map<String, dynamic> json) {
    if (json['v'] != version) return null;
    final kind = MeshKind.fromCode(json['k']);
    final envelopeId = json['id'];
    final senderId = json['s'];
    final sentAt = json['t'];
    final ttl = json['ttl'];
    if (kind == null ||
        envelopeId is! String ||
        envelopeId.isEmpty ||
        senderId is! String ||
        senderId.isEmpty ||
        sentAt is! int ||
        sentAt <= 0 ||
        ttl is! int ||
        ttl < 0) {
      return null;
    }

    final contents = <MeshContent>[];
    final rawContents = json['c'];
    if (rawContents != null) {
      if (rawContents is! List) return null;
      for (final raw in rawContents) {
        if (raw is! Map) return null;
        try {
          contents.add(MeshContent.fromJson(Map<String, dynamic>.from(raw)));
        } on FormatException {
          return null;
        }
      }
    }

    final acked = <String>[];
    final rawAcked = json['ac'];
    if (rawAcked != null) {
      if (rawAcked is! List) return null;
      for (final item in rawAcked) {
        if (item is! String || item.isEmpty) return null;
        acked.add(item);
      }
    }

    switch (kind) {
      case MeshKind.content:
        if (contents.isEmpty) return null;
      case MeshKind.ack:
        if (acked.isEmpty) return null;
    }
    return MeshEnvelope(
      kind: kind,
      envelopeId: envelopeId,
      senderId: senderId,
      sentAt: sentAt,
      ttl: ttl,
      contents: contents,
      ackedContentIds: acked,
    );
  }
}

/// A tiny bounded set used to de-duplicate envelope and content ids.
class BoundedIdSet {
  BoundedIdSet(this.maxEntries);

  final int maxEntries;
  final LinkedHashSet<String> _ids = LinkedHashSet<String>();

  bool add(String id) {
    if (!_ids.add(id)) return false;
    while (_ids.length > maxEntries) {
      _ids.remove(_ids.first);
    }
    return true;
  }

  bool contains(String id) => _ids.contains(id);

  int get length => _ids.length;
}
