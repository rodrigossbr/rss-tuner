import 'dart:async';

import '../models/radio_station.dart';
import '../models/tuner_state.dart';
import 'radio_audio_engine.dart';

class StubRadioAudioEngine implements RadioAudioEngine {
  final _statusController = StreamController<PlaybackStatus>.broadcast();
  final _errorController = StreamController<String?>.broadcast();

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
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> dispose() async {
    await _statusController.close();
    await _errorController.close();
  }
}

RadioAudioEngine createAudioEngine() => StubRadioAudioEngine();
