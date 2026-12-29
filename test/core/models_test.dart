import 'package:flutter_test/flutter_test.dart';
import 'package:rss_tuner/core/i18n/app_i18n.dart';
import 'package:rss_tuner/core/models/neon_theme_preset.dart';
import 'package:rss_tuner/core/models/radio_station.dart';
import 'package:rss_tuner/core/models/tuner_state.dart';

void main() {
  group('RadioStation & StationCatalog', () {
    test('parses JSON, deduplicates backup URLs, and round-trips cleanly', () {
      final station = RadioStation.fromJson(const <String, dynamic>{
        'id': 'gaucha-poa',
        'name': 'Rádio Gaúcha',
        'shortName': 'Gaúcha POA',
        'network': 'Gaúcha',
        'frequency': '93.7',
        'band': 'FM',
        'city': 'Porto Alegre',
        'region': 'Metropolitana',
        'tagline': 'Ao vivo 24h',
        'streamUrl': 'https://primary.example/playlist.m3u8',
        'backupUrls': <String>[
          'https://primary.example/playlist.m3u8',
          'https://backup.example/playlist.m3u8',
        ],
        'radioBrowserUuid': 'uuid-1',
        'presetSlot': 1,
      });

      expect(station.frequencyMhz, 93.7);
      expect(station.allStreamUrls, <String>[
        'https://primary.example/playlist.m3u8',
        'https://backup.example/playlist.m3u8',
      ]);

      final updated = station.copyWith(streamUrl: 'https://new.example/playlist.m3u8');
      expect(updated.streamUrl, 'https://new.example/playlist.m3u8');

      final catalog = StationCatalog.fromJson(<String, dynamic>{
        'schemaVersion': 1,
        'updatedAt': '2026-12-29T00:00:00Z',
        'source': 'Test',
        'stations': <Map<String, dynamic>>[station.toJson()],
      });

      expect(catalog.stations.length, 1);
      expect(catalog.toJson()['schemaVersion'], 1);
    });
  });

  group('NeonThemePreset & TunerSnapshot', () {
    test('resolves presets by id with fallback and updates snapshot state', () {
      expect(NeonThemePreset.presets.length, 6);
      expect(NeonThemePreset.byId('synthwave').name, 'Synthwave');
      expect(NeonThemePreset.byId('unknown-id').id, 'rss-cyber');

      const snap = TunerSnapshot();
      expect(snap.isPlaying, isFalse);
      final playing = snap.copyWith(status: PlaybackStatus.playing, volume: 0.7);
      expect(playing.isPlaying, isTrue);
      expect(playing.volume, 0.7);

      final withErr = playing.copyWith(
        status: PlaybackStatus.error,
        errorMessage: 'Falha',
      );
      expect(withErr.errorMessage, 'Falha');
      expect(withErr.copyWith(clearError: true).errorMessage, isNull);
    });
  });

  group('AppLang & AppStrings', () {
    test('parses ?lang= query params cleanly and resolves PT/EN dictionaries', () {
      expect(AppLang.parse('pt'), AppLang.pt);
      expect(AppLang.parse('pt-BR'), AppLang.pt);
      expect(AppLang.parse('en'), AppLang.en);
      expect(AppLang.parse('en-US'), AppLang.en);
      expect(AppLang.parse('fr'), isNull);
      expect(AppLang.detectFromUrl(Uri.parse('https://rodrigossbr.github.io/rss-tuner/?lang=en')), AppLang.en);
      expect(AppLang.detectFromUrl(Uri.parse('https://rodrigossbr.github.io/rss-tuner/?lang=pt')), AppLang.pt);
      expect(AppLang.detectFromUrl(Uri.parse('https://rodrigossbr.github.io/rss-tuner/')), isNull);
      expect(AppStrings.of(AppLang.pt).syncLinks, 'Sincronizar Links');
      expect(AppStrings.of(AppLang.en).syncLinks, 'Sync Links');
    });
  });
}
