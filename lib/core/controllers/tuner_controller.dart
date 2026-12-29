import 'dart:async';

import 'package:flutter/foundation.dart';

import '../audio/carplay_bridge_service.dart';
import '../audio/radio_audio_engine.dart';
import '../models/neon_theme_preset.dart';
import '../models/radio_station.dart';
import '../models/tuner_state.dart';
import '../services/station_catalog_service.dart';
import '../services/tuner_preferences_service.dart';

class TunerController extends ChangeNotifier {
  TunerController({
    StationCatalogService? catalogService,
    TunerPreferencesService? preferencesService,
    RadioAudioEngine? audioEngine,
    CarPlayBridgeService? carPlayBridge,
  })  : _catalogService = catalogService ?? StationCatalogService(),
        _preferencesService = preferencesService ?? TunerPreferencesService(),
        _audioEngine = audioEngine ?? createPlatformAudioEngine(),
        _carPlayBridge = carPlayBridge ?? CarPlayBridgeService();

  final StationCatalogService _catalogService;
  final TunerPreferencesService _preferencesService;
  final RadioAudioEngine _audioEngine;
  final CarPlayBridgeService _carPlayBridge;

  List<RadioStation> _stations = const <RadioStation>[];
  Set<String> _favoriteIds = <String>{};
  Map<int, String> _presetSlots = <int, String>{};
  NeonThemePreset _theme = NeonThemePreset.presets.first;
  TunerSnapshot _snapshot = const TunerSnapshot();
  String _selectedState = 'ALL';
  String _selectedFilter = 'Todas';
  String _catalogUpdatedAt = '';
  String _catalogSource = 'Catálogo Local';
  bool _syncingCatalog = false;
  bool _ready = false;

  StreamSubscription<PlaybackStatus>? _statusSub;
  StreamSubscription<String?>? _errorSub;
  RadioStation? _failoverStation;
  List<String> _remainingFailoverUrls = <String>[];
  bool _triedRadioBrowserHeal = false;
  bool _handlingAsyncFailover = false;

  List<RadioStation> get stations => List<RadioStation>.unmodifiable(_stations);
  Set<String> get favoriteIds => Set<String>.unmodifiable(_favoriteIds);
  Map<int, String> get presetSlots => Map<int, String>.unmodifiable(_presetSlots);
  NeonThemePreset get theme => _theme;
  TunerSnapshot get snapshot => _snapshot;
  String get selectedState => _selectedState;
  String get selectedFilter => _selectedFilter;
  String get catalogUpdatedAt => _catalogUpdatedAt;
  String get catalogSource => _catalogSource;
  bool get syncingCatalog => _syncingCatalog;
  bool get ready => _ready;

  List<String> get availableStates => const <String>['ALL', 'RS', 'SC'];

  List<String> get availableFilters => switch (_selectedState) {
        'RS' => const <String>['Todas', 'Favoritas', 'Gaúcha', 'Atlântida', '92 & 102.3'],
        'SC' => const <String>['Todas', 'Favoritas', 'Atlântida', 'CBN', 'Itapema'],
        _ => const <String>['Todas', 'Favoritas', 'Gaúcha', 'Atlântida', 'CBN', 'Musicais'],
      };

  List<RadioStation> get filteredStations {
    final byState = _selectedState == 'ALL'
        ? _stations
        : _stations.where((s) => s.state == _selectedState).toList();

    return switch (_selectedFilter) {
      'Favoritas' => byState.where((s) => _favoriteIds.contains(s.id)).toList(),
      'Gaúcha' => byState.where((s) => s.network == 'Gaúcha').toList(),
      'Atlântida' => byState.where((s) => s.network == 'Atlântida').toList(),
      'CBN' => byState.where((s) => s.network == 'CBN').toList(),
      'Itapema' => byState.where((s) => s.network == 'Itapema').toList(),
      '92 & 102.3' => byState
          .where((s) => s.network == '92 FM' || s.network == '102.3 FM')
          .toList(),
      'Musicais' => byState
          .where((s) => s.network == '92 FM' || s.network == '102.3 FM' || s.network == 'Itapema')
          .toList(),
      _ => byState,
    };
  }

  Future<void> initialize() async {
    final prefs = await _preferencesService.load();
    _theme = NeonThemePreset.byId(prefs.themeId);
    _favoriteIds = Set<String>.from(prefs.favoriteIds);
    _presetSlots = Map<int, String>.from(prefs.presetSlots);

    final initialCatalog = await _catalogService.loadInitialCatalog();
    _stations = initialCatalog.stations;
    _catalogUpdatedAt = initialCatalog.updatedAt;
    _catalogSource = 'Base Embarcada • Cache Local';

    final initialStation = _findStation(prefs.lastStationId) ??
        (_stations.isNotEmpty ? _stations.first : null);

    _snapshot = _snapshot.copyWith(
      currentStation: initialStation,
      volume: prefs.volume,
    );

    _statusSub = _audioEngine.statusStream.listen((status) {
      _snapshot = _snapshot.copyWith(
        status: status,
        clearError: status == PlaybackStatus.playing || status == PlaybackStatus.buffering,
      );
      notifyListeners();
    });

    _errorSub = _audioEngine.errorStream.listen((err) {
      if (err != null && err.isNotEmpty) {
        unawaited(_handleAsyncPlaybackError(err));
      }
    });

    await _audioEngine.initialize(
      stations: _stations,
      favoriteIds: _favoriteIds,
      onSelectStation: (id) => tuneById(id, autoPlay: true),
      onNextStation: nextStation,
      onPreviousStation: previousStation,
    );
    await _audioEngine.setVolume(prefs.volume);

    _carPlayBridge.registerCallbacks(
      onSelectStation: (id) => tuneById(id, autoPlay: true),
    );
    await _syncCarIntegrations();

    _ready = true;
    notifyListeners();

    // Non-blocking background sync with remote GitHub Pages stations.json
    unawaited(syncRemoteCatalog());
  }

  Future<bool> syncRemoteCatalog() async {
    if (_syncingCatalog) {
      return false;
    }
    _syncingCatalog = true;
    notifyListeners();

    try {
      final remote = await _catalogService.fetchRemoteCatalog();
      if (remote == null || remote.stations.isEmpty) {
        return false;
      }

      _stations = remote.stations;
      _catalogUpdatedAt = remote.updatedAt;
      _catalogSource = 'Sincronizado (Auto-Update)';

      final currentId = _snapshot.currentStation?.id;
      if (currentId != null) {
        final refreshed = _findStation(currentId);
        if (refreshed != null) {
          _snapshot = _snapshot.copyWith(currentStation: refreshed);
        }
      }

      await _syncCarIntegrations();
      return true;
    } finally {
      _syncingCatalog = false;
      notifyListeners();
    }
  }

  void setStateFilter(String state) {
    if (_selectedState == state) {
      return;
    }
    _selectedState = state;
    if (!availableFilters.contains(_selectedFilter)) {
      _selectedFilter = 'Todas';
    }
    notifyListeners();
  }

  void setFilter(String filter) {
    if (_selectedFilter == filter) {
      return;
    }
    _selectedFilter = filter;
    notifyListeners();
  }

  Future<void> setTheme(NeonThemePreset preset) async {
    _theme = preset;
    notifyListeners();
    await _preferencesService.saveThemeId(preset.id);
  }

  Future<void> toggleFavorite(String stationId) async {
    if (_favoriteIds.contains(stationId)) {
      _favoriteIds.remove(stationId);
    } else {
      _favoriteIds.add(stationId);
    }
    notifyListeners();
    await _preferencesService.saveFavoriteIds(_favoriteIds);
    await _syncCarIntegrations();
  }

  bool isFavorite(String stationId) => _favoriteIds.contains(stationId);

  RadioStation? stationForPreset(int slot) {
    final stationId = _presetSlots[slot];
    if (stationId == null) {
      return null;
    }
    return _findStation(stationId);
  }

  Future<void> saveCurrentToPreset(int slot) async {
    final current = _snapshot.currentStation;
    if (current == null || slot < 1 || slot > 6) {
      return;
    }
    _presetSlots[slot] = current.id;
    notifyListeners();
    await _preferencesService.savePresetSlots(_presetSlots);
  }

  Future<void> tunePreset(int slot) async {
    final station = stationForPreset(slot);
    if (station != null) {
      await tuneStation(station, autoPlay: true);
    }
  }

  Future<void> tuneById(String stationId, {bool autoPlay = true}) async {
    final station = _findStation(stationId);
    if (station != null) {
      await tuneStation(station, autoPlay: autoPlay);
    }
  }

  Future<void> tuneStation(RadioStation station, {bool autoPlay = true}) async {
    _snapshot = _snapshot.copyWith(
      currentStation: station,
      status: autoPlay ? PlaybackStatus.buffering : PlaybackStatus.idle,
      clearError: true,
    );
    notifyListeners();
    await _preferencesService.saveLastStationId(station.id);
    await _syncCarIntegrations();

    if (!autoPlay) {
      return;
    }

    await _playWithFailover(station);
  }

  Future<void> togglePlayPause() async {
    final current = _snapshot.currentStation;
    if (current == null) {
      return;
    }

    if (_snapshot.isPlaying || _snapshot.isBuffering) {
      await _audioEngine.pause();
      _snapshot = _snapshot.copyWith(status: PlaybackStatus.paused);
      notifyListeners();
      return;
    }

    if (_snapshot.status == PlaybackStatus.paused && _snapshot.activeStreamUrl != null) {
      await _audioEngine.resume();
      return;
    }

    await _playWithFailover(current);
  }

  Future<void> stop() async {
    await _audioEngine.stop();
    _snapshot = _snapshot.copyWith(status: PlaybackStatus.idle, clearError: true);
    notifyListeners();
  }

  Future<void> nextStation() async {
    if (_stations.isEmpty) {
      return;
    }
    final currentId = _snapshot.currentStation?.id;
    final currentIndex = _stations.indexWhere((s) => s.id == currentId);
    final nextIndex = (currentIndex + 1) % _stations.length;
    await tuneStation(_stations[nextIndex], autoPlay: true);
  }

  Future<void> previousStation() async {
    if (_stations.isEmpty) {
      return;
    }
    final currentId = _snapshot.currentStation?.id;
    final currentIndex = _stations.indexWhere((s) => s.id == currentId);
    final prevIndex = currentIndex <= 0 ? _stations.length - 1 : currentIndex - 1;
    await tuneStation(_stations[prevIndex], autoPlay: true);
  }

  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    _snapshot = _snapshot.copyWith(volume: clamped, muted: clamped == 0);
    notifyListeners();
    await _audioEngine.setVolume(clamped);
    await _preferencesService.saveVolume(clamped);
  }

  Future<void> toggleMute() async {
    final nextMuted = !_snapshot.muted;
    _snapshot = _snapshot.copyWith(muted: nextMuted);
    notifyListeners();
    await _audioEngine.setVolume(nextMuted ? 0.0 : _snapshot.volume);
  }

  Future<void> _playWithFailover(RadioStation station) async {
    final candidates = List<String>.from(station.allStreamUrls);
    _failoverStation = station;
    _remainingFailoverUrls = <String>[];
    _triedRadioBrowserHeal = false;

    for (var i = 0; i < candidates.length; i++) {
      final url = candidates[i];
      _remainingFailoverUrls = candidates.sublist(i + 1);
      try {
        _snapshot = _snapshot.copyWith(
          status: PlaybackStatus.buffering,
          activeStreamUrl: url,
          clearError: true,
        );
        notifyListeners();
        await _audioEngine.playUrl(station, url);
        return;
      } catch (_) {
        // Try next backup stream URL automatically.
      }
    }

    await _tryRadioBrowserHeal(station, triedUrls: candidates);
  }

  Future<void> _handleAsyncPlaybackError(String error) async {
    if (_handlingAsyncFailover) {
      return;
    }
    _handlingAsyncFailover = true;
    try {
      final station = _failoverStation ?? _snapshot.currentStation;
      if (station != null) {
        while (_remainingFailoverUrls.isNotEmpty) {
          final nextUrl = _remainingFailoverUrls.removeAt(0);
          try {
            _snapshot = _snapshot.copyWith(
              status: PlaybackStatus.buffering,
              activeStreamUrl: nextUrl,
              clearError: true,
            );
            notifyListeners();
            await _audioEngine.playUrl(station, nextUrl);
            return;
          } catch (_) {
            // Continue trying remaining backups.
          }
        }

        if (!_triedRadioBrowserHeal) {
          _triedRadioBrowserHeal = true;
          final healed = await _tryRadioBrowserHeal(
            station,
            triedUrls: station.allStreamUrls,
          );
          if (healed) {
            return;
          }
        }
      }

      _snapshot = _snapshot.copyWith(
        status: PlaybackStatus.error,
        errorMessage: error,
      );
      notifyListeners();
    } finally {
      _handlingAsyncFailover = false;
    }
  }

  Future<bool> _tryRadioBrowserHeal(
    RadioStation station, {
    required List<String> triedUrls,
  }) async {
    _triedRadioBrowserHeal = true;
    final healedUrl = await _catalogService.resolveFallbackUrlFromRadioBrowser(station);
    if (healedUrl != null && !triedUrls.contains(healedUrl)) {
      try {
        _snapshot = _snapshot.copyWith(
          status: PlaybackStatus.buffering,
          activeStreamUrl: healedUrl,
          clearError: true,
        );
        notifyListeners();
        await _audioEngine.playUrl(station, healedUrl);
        return true;
      } catch (_) {
        // Fall through to user-friendly error state.
      }
    }

    _snapshot = _snapshot.copyWith(
      status: PlaybackStatus.error,
      errorMessage: 'Sinal indisponível em ${station.shortName}. Tente Sincronizar Links.',
    );
    notifyListeners();
    return false;
  }

  RadioStation? _findStation(String id) {
    for (final station in _stations) {
      if (station.id == id) {
        return station;
      }
    }
    return null;
  }

  Future<void> _syncCarIntegrations() async {
    _audioEngine.syncCatalog(_stations, _favoriteIds);
    await _carPlayBridge.syncStations(
      _stations,
      favoriteIds: _favoriteIds,
      activeStationId: _snapshot.currentStation?.id,
    );
  }

  @override
  void dispose() {
    unawaited(_statusSub?.cancel());
    unawaited(_errorSub?.cancel());
    unawaited(_audioEngine.dispose());
    super.dispose();
  }
}
