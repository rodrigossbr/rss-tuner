import 'radio_station.dart';

enum PlaybackStatus {
  idle,
  buffering,
  playing,
  paused,
  error,
}

class TunerSnapshot {
  const TunerSnapshot({
    this.status = PlaybackStatus.idle,
    this.currentStation,
    this.activeStreamUrl,
    this.volume = 0.85,
    this.muted = false,
    this.errorMessage,
  });

  final PlaybackStatus status;
  final RadioStation? currentStation;
  final String? activeStreamUrl;
  final double volume;
  final bool muted;
  final String? errorMessage;

  bool get isPlaying => status == PlaybackStatus.playing;
  bool get isBuffering => status == PlaybackStatus.buffering;

  TunerSnapshot copyWith({
    PlaybackStatus? status,
    RadioStation? currentStation,
    String? activeStreamUrl,
    double? volume,
    bool? muted,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TunerSnapshot(
      status: status ?? this.status,
      currentStation: currentStation ?? this.currentStation,
      activeStreamUrl: activeStreamUrl ?? this.activeStreamUrl,
      volume: volume ?? this.volume,
      muted: muted ?? this.muted,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
