import 'dart:convert';

import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:hive_ce/hive.dart';
import 'package:injectable/injectable.dart';

/// A cached JSON payload and when it was saved.
class CachedEntry {
  final Object? json;
  final DateTime savedAt;

  const CachedEntry(this.json, this.savedAt);
}

/// Keeps the last good server responses in a Hive box so the app can show
/// them offline.
@lazySingleton
class CacheStore {
  static const String boxName = 'topup_cache';
  static const String _lastSyncedKey = '__last_synced_at';

  final Box<String> _box;
  final AppClock _clock;

  CacheStore(@Named(CacheStore.boxName) this._box, this._clock);

  Future<void> write(String key, Object? json) async {
    final now = _clock.now().toUtc();
    await _box.put(key, jsonEncode({'savedAt': now.toIso8601String(), 'data': json}));
    await _box.put(_lastSyncedKey, now.toIso8601String());
  }

  CachedEntry? read(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return CachedEntry(decoded['data'], DateTime.parse(decoded['savedAt'] as String));
    } on FormatException {
      return null;
    }
  }

  /// When any response was last saved from the server.
  DateTime? get lastSyncedAt {
    final raw = _box.get(_lastSyncedKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> clear() => _box.clear();
}

/// Cache keys, one per cached endpoint.
abstract final class CacheKeys {
  static const String user = 'user';
  static const String beneficiaries = 'beneficiaries';
  static const String options = 'topup_options';

  static String usage(String month) => 'usage_$month';

  static String historyFirstPage({required int pageSize, String? month}) => 'history_${month ?? 'all'}_$pageSize';
}
