import 'dart:async';
import 'dart:js_interop';

import '../models/radio_station.dart';
import '../models/tuner_state.dart';
import 'radio_audio_engine.dart';

@JS('RssHlsBridge')
extension type _RssHlsBridge._(JSObject _) implements JSObject {
  external void setCallbacks(JSFunction onState, JSFunction onError);
  external void play(String url, String title, String subtitle);
  external void pause();
  external void resume();
  external void stop();
  external void setVolume(double volume);
}

@JS('RssHlsBridge')
external _RssHlsBridge? get _bridge;

class WebHlsRadioAudioEngine implements RadioAudioEngine {
  final _statusController = StreamController<PlaybackStatus>.broadcast();
  final _errorController = StreamController<String?>.broadcast();
  Completer<void>? _pendingLoad;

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
  }) async {
    final bridge = _bridge;
    if (bridge == null) {
      return;
    }

    bridge.setCallbacks(
      ((JSString status) {
        final mapped = switch (status.toDart) {
          'buffering' => PlaybackStatus.buffering,
          'playing' => PlaybackStatus.playing,
          'paused' => PlaybackStatus.paused,
          'error' => PlaybackStatus.error,
          _ => PlaybackStatus.idle,
        };
        _statusController.add(mapped);
        if (mapped == PlaybackStatus.playing && _pendingLoad != null && !_pendingLoad!.isCompleted) {
          _pendingLoad!.complete();
        }
      }).toJS,
      ((JSString message) {
        final msg = message.toDart;
        _errorController.add(msg);
        if (_pendingLoad != null && !_pendingLoad!.isCompleted) {
          _pendingLoad!.completeError(StateError(msg));
        }
      }).toJS,
    );
  }

  @override
  void syncCatalog(List<RadioStation> stations, Set<String> favoriteIds) {}

  @override
  Future<void> playUrl(RadioStation station, String streamUrl) async {
    final bridge = _bridge;
    if (bridge == null) {
      throw StateError('Player Web HLS indisponível nesta aba.');
    }

    _statusController.add(PlaybackStatus.buffering);
    _errorController.add(null);
    final completer = Completer<void>();
    _pendingLoad = completer;

    bridge.play(
      streamUrl,
      '${station.frequency} ${station.band} — ${station.name}',
      '${station.city} • Grupo RBS',
    );

    await completer.future.timeout(
      const Duration(seconds: 12),
      onTimeout: () => throw TimeoutException('Tempo esgotado ao conectar no stream HLS.'),
    );
  }

  @override
  Future<void> pause() async {
    _bridge?.pause();
    _statusController.add(PlaybackStatus.paused);
  }

  @override
  Future<void> resume() async {
    _bridge?.resume();
  }

  @override
  Future<void> stop() async {
    _bridge?.stop();
    _statusController.add(PlaybackStatus.idle);
  }

  @override
  Future<void> setVolume(double volume) async {
    _bridge?.setVolume(volume.clamp(0.0, 1.0));
  }

  @override
  Future<void> dispose() async {
    _bridge?.stop();
    await _statusController.close();
    await _errorController.close();
  }
}

RadioAudioEngine createAudioEngine() => WebHlsRadioAudioEngine();
