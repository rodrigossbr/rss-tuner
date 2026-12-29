import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rss_tuner/core/audio/radio_audio_engine.dart';
import 'package:rss_tuner/core/controllers/tuner_controller.dart';
import 'package:rss_tuner/core/models/neon_theme_preset.dart';
import 'package:rss_tuner/core/models/radio_station.dart';
import 'package:rss_tuner/core/models/tuner_state.dart';
import 'package:rss_tuner/core/services/station_catalog_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeRadioAudioEngine implements RadioAudioEngine {
  final _statusController = StreamController<PlaybackStatus>.broadcast();
  final _errorController = StreamController<String?>.broadcast();
  final List<String> attemptedUrls = <String>[];
  final Set<String> failingUrls = <String>{};
  double lastVolume = 1.0;

  @override
  Stream<PlaybackStatus> get statusStream => _statusController.stream;

  @override
  Stream<String?> get errorStream => _errorController.stream;

  @override
  Future<void> initialize({
    required List<RadioStation> stations,
    required Set<String> favoriteIds,
    required StationSelectionCallback onSelectStation,
    required StepStationCallback onNextStation,
    required StepStationCallback onPreviousStation,
  }) async {}

  @override
  void syncCatalog(List<RadioStation> stations, Set<String> favoriteIds) {}

  @override
  Future<void> playUrl(RadioStation station, String streamUrl) async {
    attemptedUrls.add(streamUrl);
    if (failingUrls.contains(streamUrl)) {
      throw StateError('Simulated stream error');
    }
    _statusController.add(PlaybackStatus.playing);
  }

  @override
  Future<void> pause() async {
    _statusController.add(PlaybackStatus.paused);
  }

  @override
  Future<void> resume() async {
    _statusController.add(PlaybackStatus.playing);
  }

  @override
  Future<void> stop() async {
    _statusController.add(PlaybackStatus.idle);
  }

  @override
  Future<void> setVolume(double volume) async {
    lastVolume = volume;
  }

  @override
  Future<void> dispose() async {
    await _statusController.close();
    await _errorController.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('tunes stations with automatic backup failover, presets, favorites, filters, and neon theme persistence', () async {
    final fakeEngine = FakeRadioAudioEngine();
    final offlineClient = MockClient((_) async => http.Response('offline', 503));
    final controller = TunerController(
      catalogService: StationCatalogService(httpClient: offlineClient),
      audioEngine: fakeEngine,
    );

    await controller.initialize();
    expect(controller.ready, isTrue);
    expect(controller.stations.length, 40);
    expect(controller.snapshot.currentStation?.id, 'gaucha-poa');

    // State selector filtering: RS (15) vs SC (13) vs PR (12)
    controller.setStateFilter('RS');
    expect(controller.filteredStations.length, 15);
    controller.setStateFilter('SC');
    expect(controller.filteredStations.length, 13);
    expect(controller.filteredStations.any((s) => s.id == 'atlantida-floripa'), isTrue);
    expect(controller.filteredStations.any((s) => s.id == 'cbn-floripa'), isTrue);
    controller.setStateFilter('PR');
    expect(controller.filteredStations.length, 12);
    expect(controller.filteredStations.any((s) => s.id == '98fm-curitiba'), isTrue);
    expect(controller.filteredStations.any((s) => s.id == 'mundo-livre-curitiba'), isTrue);
    controller.setStateFilter('ALL');
    expect(controller.filteredStations.length, 40);

    // Fail primary URL of Gaúcha POA -> automatically fails over to Azion backup URL
    final gaucha = controller.snapshot.currentStation!;
    fakeEngine.failingUrls.add(gaucha.streamUrl);

    await controller.togglePlayPause();
    expect(fakeEngine.attemptedUrls.length, 2);
    expect(controller.snapshot.activeStreamUrl, gaucha.backupUrls.first);

    // Pause, resume, next, previous, stop
    await controller.togglePlayPause();
    expect(controller.snapshot.status, PlaybackStatus.paused);

    await controller.nextStation();
    expect(controller.snapshot.currentStation?.id, 'atlantida-poa');

    await controller.previousStation();
    expect(controller.snapshot.currentStation?.id, 'gaucha-poa');

    await controller.stop();
    expect(controller.snapshot.status, PlaybackStatus.idle);

    // Volume & mute
    await controller.setVolume(0.5);
    expect(fakeEngine.lastVolume, 0.5);
    await controller.toggleMute();
    expect(controller.snapshot.muted, isTrue);
    expect(fakeEngine.lastVolume, 0.0);

    // Theme switching
    await controller.setTheme(NeonThemePreset.byId('synthwave'));
    expect(controller.theme.id, 'synthwave');

    // Presets & Favorites & Filters
    await controller.tunePreset(3);
    expect(controller.snapshot.currentStation?.id, '92-fm');

    await controller.saveCurrentToPreset(6);
    expect(controller.stationForPreset(6)?.id, '92-fm');

    await controller.toggleFavorite('92-fm');
    expect(controller.isFavorite('92-fm'), isTrue);

    controller.toggleFavoritesOnly();
    expect(controller.favoritesOnly, isTrue);
    expect(controller.filteredStations.any((s) => s.id == '92-fm'), isTrue);
    expect(controller.filteredStations.every((s) => controller.isFavorite(s.id)), isTrue);
    controller.toggleFavoritesOnly();
    expect(controller.favoritesOnly, isFalse);

    controller.dispose();
  });
}
