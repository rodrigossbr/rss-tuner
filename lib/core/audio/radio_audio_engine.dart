import 'dart:async';

import '../models/radio_station.dart';
import '../models/tuner_state.dart';

import 'radio_audio_engine_stub.dart'
    if (dart.library.js_interop) 'radio_audio_engine_web.dart'
    if (dart.library.io) 'radio_audio_engine_io.dart' as platform_engine;

typedef StationSelectionCallback = Future<void> Function(String stationId);
typedef StepStationCallback = Future<void> Function();

abstract class RadioAudioEngine {
  Stream<PlaybackStatus> get statusStream;
  Stream<String?> get errorStream;

  Future<void> initialize({
    required List<RadioStation> stations,
    required Set<String> favoriteIds,
    required StationSelectionCallback onSelectStation,
    required StepStationCallback onNextStation,
    required StepStationCallback onPreviousStation,
  });

  void syncCatalog(List<RadioStation> stations, Set<String> favoriteIds);

  Future<void> playUrl(RadioStation station, String streamUrl);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> setVolume(double volume);
  Future<void> dispose();
}

RadioAudioEngine createPlatformAudioEngine() => platform_engine.createAudioEngine();
