import 'package:shared_preferences/shared_preferences.dart';

/// The bits of identity the marketplace keeps between visits.
///
/// A listing is owned by whoever posts it, so the app remembers the listing
/// ids created on this device plus the name and language picked in Profile.
class MarketProfile {
  const MarketProfile({
    this.name = '',
    this.language = 0,
    this.senderId,
    this.listingIds = const <String>{},
  });

  final String name;
  final int language;
  final String? senderId;
  final Set<String> listingIds;

  MarketProfile copyWith({
    String? name,
    int? language,
    String? senderId,
    Set<String>? listingIds,
  }) {
    return MarketProfile(
      name: name ?? this.name,
      language: language ?? this.language,
      senderId: senderId ?? this.senderId,
      listingIds: listingIds ?? this.listingIds,
    );
  }
}

abstract interface class ProfileStore {
  Future<MarketProfile> load();

  Future<void> save(MarketProfile profile);
}

/// [ProfileStore] backed by `shared_preferences` on web and Android.
///
/// Storage failures never break the app: a private-mode browser or a missing
/// plugin simply behaves like a fresh install.
class PrefsProfileStore implements ProfileStore {
  static const _nameKey = 'circuloop.profile.name';
  static const _languageKey = 'circuloop.profile.language';
  static const _senderKey = 'circuloop.profile.sender_id';
  static const _mineKey = 'circuloop.profile.my_listings';

  @override
  Future<MarketProfile> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return MarketProfile(
        name: prefs.getString(_nameKey) ?? '',
        language: prefs.getInt(_languageKey) ?? 0,
        senderId: prefs.getString(_senderKey),
        listingIds: (prefs.getStringList(_mineKey) ?? const <String>[]).toSet(),
      );
    } catch (_) {
      return const MarketProfile();
    }
  }

  @override
  Future<void> save(MarketProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_nameKey, profile.name);
      await prefs.setInt(_languageKey, profile.language);
      final senderId = profile.senderId;
      if (senderId != null && senderId.isNotEmpty) {
        await prefs.setString(_senderKey, senderId);
      }
      await prefs.setStringList(_mineKey, profile.listingIds.toList()..sort());
    } catch (_) {
      // Best effort: the in-memory state is still correct for this visit.
    }
  }
}

/// In-memory [ProfileStore] for widget tests.
class MemoryProfileStore implements ProfileStore {
  MemoryProfileStore([this.profile = const MarketProfile()]);

  MarketProfile profile;

  @override
  Future<MarketProfile> load() async => profile;

  @override
  Future<void> save(MarketProfile profile) async => this.profile = profile;
}
