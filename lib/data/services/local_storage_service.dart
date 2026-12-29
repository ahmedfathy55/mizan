import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/group_state.dart';
import '../../domain/models/lan_sync_config.dart';

abstract interface class KeyValueStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
}

class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<SharedPreferencesStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPreferencesStore(prefs);
  }

  @override
  Future<String?> getString(String key) async => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }
}

class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> getString(String key) async => _data[key];

  @override
  Future<void> setString(String key, String value) async {
    _data[key] = value;
  }
}

class LocalStorageService {
  LocalStorageService(this._store);

  static const String groupStateKey = 'mizan_closed_group_v1';
  static const String localeKey = 'mizan_locale_v1';
  static const String themeModeKey = 'mizan_theme_mode_v1';
  static const String syncConfigKey = 'mizan_lan_sync_v1';
  static const String lastSeenRanksKey = 'mizan_last_ranks_v1';

  final KeyValueStore _store;

  Future<GroupState?> loadGroupState() async {
    final raw = await _store.getString(groupStateKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return GroupState.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveGroupState(GroupState state) async {
    await _store.setString(groupStateKey, jsonEncode(state.toJson()));
  }

  Future<AppLocale> loadLocale() async {
    final raw = await _store.getString(localeKey);
    return AppLocale.fromCode(raw);
  }

  Future<void> saveLocale(AppLocale locale) async {
    await _store.setString(localeKey, locale.code);
  }

  Future<AppThemeMode> loadThemeMode() async {
    final raw = await _store.getString(themeModeKey);
    return AppThemeMode.fromCode(raw);
  }

  Future<void> saveThemeMode(AppThemeMode mode) async {
    await _store.setString(themeModeKey, mode.code);
  }

  Future<LanSyncConfig> loadSyncConfig() async {
    final raw = await _store.getString(syncConfigKey);
    if (raw == null || raw.isEmpty) {
      return LanSyncConfig(lastSyncedAt: DateTime.now().millisecondsSinceEpoch);
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return LanSyncConfig(
          lastSyncedAt: DateTime.now().millisecondsSinceEpoch,
        );
      }
      return LanSyncConfig.fromJson(decoded);
    } catch (_) {
      return LanSyncConfig(lastSyncedAt: DateTime.now().millisecondsSinceEpoch);
    }
  }

  Future<void> saveSyncConfig(LanSyncConfig config) async {
    await _store.setString(syncConfigKey, jsonEncode(config.toJson()));
  }

  Future<Map<String, int>> loadLastSeenRanks() async {
    final raw = await _store.getString(lastSeenRanksKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      return decoded.map(
        (key, value) => MapEntry(key, (value as num?)?.toInt() ?? 1),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> saveLastSeenRanks(Map<String, int> ranks) async {
    await _store.setString(lastSeenRanksKey, jsonEncode(ranks));
  }
}
