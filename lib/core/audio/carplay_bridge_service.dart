import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/radio_station.dart';

/// Bridges Flutter station list & playback selection to Apple CarPlay's
/// native Swift `CarPlaySceneDelegate` (`CPListTemplate` + `CPNowPlayingTemplate`).
/// Safely no-ops on Web, Android, and Desktop platforms.
class CarPlayBridgeService {
  CarPlayBridgeService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('dev.rodrigossbr.rss_tuner/carplay');

  final MethodChannel _channel;

  bool get _isIos => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  void registerCallbacks({
    required Future<void> Function(String stationId) onSelectStation,
  }) {
    if (!_isIos) {
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'selectStation' && call.arguments is String) {
        await onSelectStation(call.arguments as String);
      }
    });
  }

  Future<void> syncStations(
    List<RadioStation> stations, {
    required Set<String> favoriteIds,
    String? activeStationId,
  }) async {
    if (!_isIos) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('syncStations', <String, dynamic>{
        'activeStationId': activeStationId,
        'stations': stations
            .map(
              (s) => <String, dynamic>{
                'id': s.id,
                'title': '${s.frequency} ${s.band} — ${s.shortName}',
                'subtitle': '${s.city} • ${s.network}',
                'isFavorite': favoriteIds.contains(s.id),
              },
            )
            .toList(),
      });
    } on MissingPluginException {
      // Running on iOS simulator/device without CarPlay scene connected.
    }
  }
}
