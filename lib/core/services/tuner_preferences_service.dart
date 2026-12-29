import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class TunerPreferences {
  const TunerPreferences({
    this.themeId = 'rss-cyber',
    this.lastStationId = 'gaucha-poa',
    this.volume = 0.85,
    this.langCode,
    this.favoriteIds = const <String>{'gaucha-poa', 'atlantida-poa'},
    this.presetSlots = const <int, String>{
      1: 'gaucha-poa',
      2: 'atlantida-poa',
      3: '92-fm',
      4: '102-3-fm',
      5: 'gaucha-serra',
      6: 'atlantida-serra',
    },
  });

  final String themeId;
  final String lastStationId;
  final double volume;
  final String? langCode;
  final Set<String> favoriteIds;
  final Map<int, String> presetSlots;
}

class TunerPreferencesService {
  static const String _themeKey = 'rss_tuner_theme_id';
  static const String _lastStationKey = 'rss_tuner_last_station_id';
  static const String _volumeKey = 'rss_tuner_volume';
  static const String _langKey = 'rss_tuner_lang';
  static const String _favoritesKey = 'rss_tuner_favorite_ids';
  static const String _presetsKey = 'rss_tuner_preset_slots';

  Future<TunerPreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    const defaults = TunerPreferences();

    final themeId = prefs.getString(_themeKey) ?? defaults.themeId;
    final lastStationId = prefs.getString(_lastStationKey) ?? defaults.lastStationId;
    final volume = (prefs.getDouble(_volumeKey) ?? defaults.volume).clamp(0.0, 1.0);
    final langCode = prefs.getString(_langKey);
    final favList = prefs.getStringList(_favoritesKey);
    final favoriteIds = favList != null ? favList.toSet() : defaults.favoriteIds;

    Map<int, String> presetSlots = Map<int, String>.from(defaults.presetSlots);
    final presetsRaw = prefs.getString(_presetsKey);
    if (presetsRaw != null && presetsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(presetsRaw);
        if (decoded is Map<String, dynamic>) {
          final parsed = <int, String>{};
          decoded.forEach((key, value) {
            final slot = int.tryParse(key);
            if (slot != null && slot >= 1 && slot <= 6 && value is String && value.isNotEmpty) {
              parsed[slot] = value;
            }
          });
          if (parsed.isNotEmpty) {
            presetSlots = parsed;
          }
        }
      } catch (_) {
        // Keep defaults on malformed JSON.
      }
    }

    return TunerPreferences(
      themeId: themeId,
      lastStationId: lastStationId,
      volume: volume,
      langCode: langCode,
      favoriteIds: favoriteIds,
      presetSlots: presetSlots,
    );
  }

  Future<void> saveLangCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, code);
  }

  Future<void> saveThemeId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, id);
  }

  Future<void> saveLastStationId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastStationKey, id);
  }

  Future<void> saveVolume(double volume) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_volumeKey, volume.clamp(0.0, 1.0));
  }

  Future<void> saveFavoriteIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, ids.toList());
  }

  Future<void> savePresetSlots(Map<int, String> slots) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      slots.map((slot, stationId) => MapEntry(slot.toString(), stationId)),
    );
    await prefs.setString(_presetsKey, encoded);
  }
}
