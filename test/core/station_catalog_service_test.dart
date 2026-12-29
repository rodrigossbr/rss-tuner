import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rss_tuner/core/models/radio_station.dart';
import 'package:rss_tuner/core/services/station_catalog_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('loads bundled RBS catalog, fetches remote update, caches it, and heals via RadioBrowser', () async {
    final mockClient = MockClient((request) async {
      if (request.url.toString().endsWith('/stations.json')) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'schemaVersion': 3,
            'updatedAt': '2026-12-30T10:00:00Z',
            'source': 'Remote Sync',
            'stations': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'gaucha-poa',
                'name': 'Rádio Gaúcha',
                'shortName': 'Gaúcha POA',
                'network': 'Gaúcha',
                'frequency': '93.7',
                'band': 'FM',
                'city': 'Porto Alegre',
                'region': 'Metropolitana',
                'tagline': 'Ao vivo',
                'streamUrl': 'https://remote.rbs/gaucha.m3u8',
                'radioBrowserUuid': 'uuid-gaucha',
              },
            ],
          }),
          200,
          headers: <String, String>{'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (request.url.path.contains('/byuuid/uuid-gaucha')) {
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{'url_resolved': 'https://healed.rbs/gaucha.m3u8'},
          ]),
          200,
        );
      }

      return http.Response('Not found', 404);
    });

    final service = StationCatalogService(httpClient: mockClient);

    final initial = await service.loadInitialCatalog();
    expect(initial.stations.length, greaterThanOrEqualTo(10));

    final remote = await service.fetchRemoteCatalog();
    expect(remote, isNotNull);
    expect(remote!.stations.first.streamUrl, 'https://remote.rbs/gaucha.m3u8');

    // Reloading now uses newer cached remote catalog
    final fromCache = await service.loadInitialCatalog();
    expect(fromCache.stations.first.streamUrl, 'https://remote.rbs/gaucha.m3u8');

    // Auto-heal via Radio Browser UUID
    final healed = await service.resolveFallbackUrlFromRadioBrowser(remote.stations.first);
    expect(healed, 'https://healed.rbs/gaucha.m3u8');

    final noUuid = await service.resolveFallbackUrlFromRadioBrowser(
      const RadioStation(
        id: 'x',
        name: 'X',
        shortName: 'X',
        network: 'RBS',
        frequency: '92.1',
        band: 'FM',
        city: 'POA',
        region: 'RS',
        tagline: '',
        streamUrl: 'https://x.test/s.m3u8',
      ),
    );
    expect(noUuid, isNull);
  });
}
