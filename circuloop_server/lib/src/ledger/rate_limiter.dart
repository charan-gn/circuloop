/// In-memory sliding-window rate limiter for the Part A ledger API.
///
/// State is process-local. For a multi-instance deployment this should be
/// replaced by a shared store (for example Redis); see README "Part A".
class RateLimiter {
  RateLimiter._();

  static final RateLimiter instance = RateLimiter._();

  final Map<String, List<int>> _hits = {};

  /// Maximum submit calls per client IP address per minute.
  static const int ipLimitPerMinute = 300;

  /// Maximum submit calls per registered actor per minute.
  static const int actorLimitPerMinute = 60;

  static const Duration _window = Duration(minutes: 1);

  /// Records an attempt for [key] if fewer than [limit] attempts happened in
  /// the last minute. Returns `false` when the caller is over the limit; the
  /// rejected attempt is not recorded, so a client that keeps retrying does
  /// not extend its own lockout window.
  bool allow(String key, {required int limit, DateTime? now}) {
    final nowMs = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final windowStart = nowMs - _window.inMilliseconds;
    final list = _hits.putIfAbsent(key, () => <int>[]);
    list.removeWhere((t) => t <= windowStart);
    if (list.length >= limit) return false;
    list.add(nowMs);
    return true;
  }

  /// Clears all windows. Intended for tests and local administration.
  void reset() => _hits.clear();

  /// Current number of recorded attempts for [key] within the window.
  int count(String key, {DateTime? now}) {
    final nowMs = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final windowStart = nowMs - _window.inMilliseconds;
    final list = _hits[key];
    if (list == null) return 0;
    list.removeWhere((t) => t <= windowStart);
    return list.length;
  }
}
