import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:media_kit/media_kit.dart' as mk;

import '../models/radio_station.dart';
import '../models/tuner_state.dart';
import 'radio_audio_engine.dart';

class TunerAudioHandler extends BaseAudioHandler {
  TunerAudioHandler({
    required this.player,
    required this.onSelectStation,
    required this.onNextStation,
    required this.onPreviousStation,
  }) {
    _playerSubscription = player.playbackEventStream.listen(_broadcastState);
  }

  static const String rootId = AudioService.browsableRootId;
  static const String favoritesFolderId = 'folder_favorites';
  static const String rsFolderId = 'folder_rs';
  static const String scFolderId = 'folder_sc';
  static const String prFolderId = 'folder_pr';
  static const String allStationsFolderId = 'folder_all';

  final AudioPlayer player;
  final StationSelectionCallback onSelectStation;
  final StepStationCallback onNextStation;
  final StepStationCallback onPreviousStation;

  List<RadioStation> _stations = const <RadioStation>[];
  Set<String> _favoriteIds = const <String>{};
  StreamSubscription<PlaybackEvent>? _playerSubscription;

  void updateCatalog(List<RadioStation> stations, Set<String> favoriteIds) {
    _stations = stations;
    _favoriteIds = favoriteIds;
  }

  void setNowPlaying(RadioStation station) {
    mediaItem.add(
      MediaItem(
        id: station.id,
        album: '${station.frequency} ${station.band} • ${station.city}',
        title: station.name,
        artist: station.tagline.isNotEmpty
            ? station.tagline
            : '${station.group} • ${station.city}/${station.state}',
        playable: true,
        extras: <String, dynamic>{
          'frequency': station.frequency,
          'network': station.network,
        },
      ),
    );
  }

  @override
  Future<List<MediaItem>> getChildren(
    String parentMediaId, [
    Map<String, dynamic>? options,
  ]) async {
    if (parentMediaId == rootId) {
      return const <MediaItem>[
        MediaItem(
          id: favoritesFolderId,
          title: 'Favoritas',
          playable: false,
        ),
        MediaItem(
          id: rsFolderId,
          title: 'Rio Grande do Sul (RS)',
          playable: false,
        ),
        MediaItem(
          id: scFolderId,
          title: 'Santa Catarina (SC)',
          playable: false,
        ),
        MediaItem(
          id: prFolderId,
          title: 'Paraná (PR)',
          playable: false,
        ),
        MediaItem(
          id: allStationsFolderId,
          title: 'Todas as Rádios (Sul)',
          playable: false,
        ),
      ];
    }

    final list = switch (parentMediaId) {
      favoritesFolderId => _stations.where((s) => _favoriteIds.contains(s.id)).toList(),
      rsFolderId => _stations.where((s) => s.state == 'RS').toList(),
      scFolderId => _stations.where((s) => s.state == 'SC').toList(),
      prFolderId => _stations.where((s) => s.state == 'PR').toList(),
      _ => _stations,
    };

    return list
        .map(
          (station) => MediaItem(
            id: station.id,
            title: '${station.frequency} ${station.band} — ${station.shortName}',
            album: station.city,
            artist: station.network,
            playable: true,
          ),
        )
        .toList();
  }

  @override
  Future<void> playFromMediaId(
    String mediaId, [
    Map<String, dynamic>? extras,
  ]) async {
    await onSelectStation(mediaId);
  }

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> stop() async {
    await player.stop();
    await super.stop();
  }

  @override
  Future<void> skipToNext() => onNextStation();

  @override
  Future<void> skipToPrevious() => onPreviousStation();

  void _broadcastState(PlaybackEvent event) {
    final playing = player.playing;
    playbackState.add(
      playbackState.value.copyWith(
        controls: <MediaControl>[
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.stop,
          MediaControl.skipToNext,
        ],
        systemActions: const <MediaAction>{
          MediaAction.play,
          MediaAction.pause,
          MediaAction.stop,
          MediaAction.skipToNext,
          MediaAction.skipToPrevious,
        },
        androidCompactActionIndices: const <int>[0, 1, 3],
        processingState: switch (player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: playing,
      ),
    );
  }

  Future<void> close() async {
    await _playerSubscription?.cancel();
  }
}

class NativeRadioAudioEngine implements RadioAudioEngine {
  final _statusController = StreamController<PlaybackStatus>.broadcast();
  final _errorController = StreamController<String?>.broadcast();

  // Desktop (Windows/Linux) uses full libmpv via media_kit directly for
  // rock-solid HLS (.m3u8 + MPEG-TS + AAC) live radio playback.
  mk.Player? _mkPlayer;
  StreamSubscription<bool>? _mkPlayingSub;
  StreamSubscription<bool>? _mkBufferingSub;
  StreamSubscription<String>? _mkErrorSub;
  StreamSubscription<mk.AudioParams>? _mkAudioParamsSub;
  bool _mkHasOpenedStream = false;

  // Mobile & macOS use native ExoPlayer / AVPlayer via just_audio + audio_service
  // (supporting Android Auto MediaBrowserService & iOS Lock Screen / CarPlay).
  AudioPlayer? _justAudioPlayer;
  TunerAudioHandler? _handler;
  StreamSubscription<PlayerState>? _justAudioStateSub;

  bool _initialized = false;

  bool get _useMediaKitDirect => Platform.isWindows || Platform.isLinux;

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
    if (_initialized) {
      syncCatalog(stations, favoriteIds);
      return;
    }

    if (_useMediaKitDirect) {
      mk.MediaKit.ensureInitialized();
      final player = mk.Player(
        configuration: const mk.PlayerConfiguration(
          title: 'RSS Tuner — Rádio Digital',
          protocolWhitelist: <String>[
            'udp',
            'rtp',
            'tcp',
            'tls',
            'data',
            'file',
            'http',
            'https',
            'crypto',
          ],
          logLevel: mk.MPVLogLevel.error,
        ),
      );
      _mkPlayer = player;

      _mkPlayingSub = player.stream.playing.listen((_) => _emitMediaKitStatus());
      _mkBufferingSub = player.stream.buffering.listen((_) => _emitMediaKitStatus());
      _mkAudioParamsSub = player.stream.audioParams.listen((_) => _emitMediaKitStatus());

      _mkErrorSub = player.stream.error.listen((error) {
        if (error.trim().isEmpty) {
          return;
        }
        _errorController.add(error);
      });

      _initialized = true;
      return;
    }

    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    final player = AudioPlayer();
    _justAudioPlayer = player;

    if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
      try {
        _handler = await AudioService.init(
          builder: () => TunerAudioHandler(
            player: player,
            onSelectStation: onSelectStation,
            onNextStation: onNextStation,
            onPreviousStation: onPreviousStation,
          ),
          config: const AudioServiceConfig(
            androidNotificationChannelId: 'dev.rodrigossbr.rss_tuner.channel.audio',
            androidNotificationChannelName: 'RSS Tuner — Rádio Digital',
            androidNotificationOngoing: true,
            androidStopForegroundOnPause: true,
          ),
        );
        _handler?.updateCatalog(stations, favoriteIds);
      } catch (_) {
        // Fallback to direct AudioPlayer if AudioService is unavailable in test/headless runner.
      }
    }

    _justAudioStateSub = player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering) {
        _statusController.add(PlaybackStatus.buffering);
      } else if (state.playing) {
        _statusController.add(PlaybackStatus.playing);
      } else if (state.processingState == ProcessingState.idle) {
        _statusController.add(PlaybackStatus.idle);
      } else {
        _statusController.add(PlaybackStatus.paused);
      }
    });

    _initialized = true;
  }

  void _emitMediaKitStatus() {
    final player = _mkPlayer;
    if (player == null || !_mkHasOpenedStream) {
      _statusController.add(PlaybackStatus.idle);
      return;
    }
    if (player.state.buffering) {
      _statusController.add(PlaybackStatus.buffering);
    } else if (player.state.playing) {
      _statusController.add(PlaybackStatus.playing);
    } else {
      _statusController.add(PlaybackStatus.paused);
    }
  }

  @override
  void syncCatalog(List<RadioStation> stations, Set<String> favoriteIds) {
    _handler?.updateCatalog(stations, favoriteIds);
  }

  @override
  Future<void> playUrl(RadioStation station, String streamUrl) async {
    _statusController.add(PlaybackStatus.buffering);
    _errorController.add(null);

    if (_useMediaKitDirect) {
      final player = _mkPlayer;
      if (player == null) {
        throw StateError('MediaKit player not initialized');
      }
      _mkHasOpenedStream = true;
      await player.open(mk.Media(streamUrl), play: true);
      return;
    }

    final player = _justAudioPlayer;
    if (player == null) {
      throw StateError('Audio player not initialized');
    }

    _handler?.setNowPlaying(station);
    await player.setUrl(streamUrl);
    await player.play();
  }

  @override
  Future<void> pause() async {
    if (_useMediaKitDirect) {
      await _mkPlayer?.pause();
      return;
    }
    await _justAudioPlayer?.pause();
  }

  @override
  Future<void> resume() async {
    if (_useMediaKitDirect) {
      await _mkPlayer?.play();
      return;
    }
    await _justAudioPlayer?.play();
  }

  @override
  Future<void> stop() async {
    if (_useMediaKitDirect) {
      _mkHasOpenedStream = false;
      await _mkPlayer?.stop();
      _statusController.add(PlaybackStatus.idle);
      return;
    }
    await _justAudioPlayer?.stop();
    _statusController.add(PlaybackStatus.idle);
  }

  @override
  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    if (_useMediaKitDirect) {
      await _mkPlayer?.setVolume(clamped * 100.0);
      return;
    }
    await _justAudioPlayer?.setVolume(clamped);
  }

  @override
  Future<void> dispose() async {
    await _mkPlayingSub?.cancel();
    await _mkBufferingSub?.cancel();
    await _mkAudioParamsSub?.cancel();
    await _mkErrorSub?.cancel();
    await _mkPlayer?.dispose();
    await _justAudioStateSub?.cancel();
    await _handler?.close();
    await _justAudioPlayer?.dispose();
    await _statusController.close();
    await _errorController.close();
  }
}

RadioAudioEngine createAudioEngine() => NativeRadioAudioEngine();
