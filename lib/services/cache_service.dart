import 'dart:collection';

/// A lightweight in-memory TTL cache for static / infrequently-changing data.
///
/// Reduces redundant Firestore round-trips by serving cached values within
/// their time-to-live (TTL) window. Use [getOrFetch] to transparently cache
/// the result of an async fetch, or [get]/[set] for manual control.
class CacheService {
  CacheService._();

  static final CacheService _instance = CacheService._();

  factory CacheService() => _instance;

  final Map<String, _CacheEntry> _store = HashMap<String, _CacheEntry>();

  /// Default TTL applied when no explicit TTL is provided.
  static const Duration defaultTtl = Duration(minutes: 5);

  /// Returns the cached value for [key] if it exists and hasn't expired.
  T? get<T>(String key) {
    final entry = _store[key];
    if (entry == null) return null;
    if (entry.isExpired) {
      _store.remove(key);
      return null;
    }
    return entry.value as T;
  }

  /// Stores [value] under [key] with an optional [ttl]
  /// (defaults to [defaultTtl]).
  void set<T>(String key, T value, {Duration? ttl}) {
    _store[key] = _CacheEntry(value, ttl ?? defaultTtl);
  }

  /// Returns the cached value for [key], or — on a miss — calls [fetcher],
  /// caches its result, and returns it.
  Future<T> getOrFetch<T>(
    String key,
    Future<T> Function() fetcher, {
    Duration? ttl,
  }) async {
    final cached = get<T>(key);
    if (cached != null) return cached;
    final value = await fetcher();
    set(key, value, ttl: ttl);
    return value;
  }

  /// Removes a single entry from the cache.
  void invalidate(String key) {
    _store.remove(key);
  }

  /// Removes all entries whose key starts with [prefix].
  /// Useful after writes to invalidate any derived queries.
  void invalidatePrefix(String prefix) {
    _store.removeWhere((key, _) => key.startsWith(prefix));
  }

  /// Clears the entire cache.
  void clear() {
    _store.clear();
  }
}

class _CacheEntry {
  final dynamic value;
  final DateTime expiresAt;

  _CacheEntry(this.value, Duration ttl) : expiresAt = DateTime.now().add(ttl);

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

