import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/radio_station.dart';

class StationCatalogService {
  StationCatalogService({
    http.Client? httpClient,
    AssetBundle? bundle,
    this.remoteCatalogUrl = defaultRemoteCatalogUrl,
  })  : _http = httpClient ?? http.Client(),
        _bundle = bundle ?? rootBundle;

  static const String defaultRemoteCatalogUrl =
      'https://rodrigossbr.github.io/rss-tuner/stations.json';
  static const String _cacheKey = 'rss_tuner_cached_catalog_v1';

  final http.Client _http;
  final AssetBundle _bundle;
  final String remoteCatalogUrl;

  Future<StationCatalog> loadInitialCatalog() async {
    final bundled = await _loadBundledCatalog();
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedRaw = prefs.getString(_cacheKey);
      if (cachedRaw != null && cachedRaw.trim().isNotEmpty) {
        final decoded = jsonDecode(cachedRaw);
        if (decoded is Map<String, dynamic>) {
          final cached = StationCatalog.fromJson(decoded);
          if (cached.stations.isNotEmpty &&
              cached.schemaVersion >= bundled.schemaVersion &&
              cached.updatedAt.compareTo(bundled.updatedAt) >= 0) {
            return cached;
          }
        }
      }
    } catch (_) {
      // Ignore corrupt cache and fall back to bundled catalog.
    }
    return bundled;
  }

  Future<StationCatalog?> fetchRemoteCatalog() async {
    try {
      final response = await _http
          .get(
            Uri.parse(remoteCatalogUrl),
            headers: const <String, String>{'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        return null;
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      final catalog = StationCatalog.fromJson(decoded);
      if (catalog.stations.isEmpty) {
        return null;
      }

      // Never downgrade a newer bundled catalog with an older remote feed.
      final bundled = await _loadBundledCatalog();
      final remoteIsNewerOrEqual = catalog.schemaVersion > bundled.schemaVersion ||
          (catalog.schemaVersion == bundled.schemaVersion &&
              catalog.updatedAt.compareTo(bundled.updatedAt) >= 0);
      if (!remoteIsNewerOrEqual) {
        return null;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(catalog.toJson()));
      return catalog;
    } catch (_) {
      return null;
    }
  }

  static const List<String> _radioBrowserMirrors = <String>[
    'https://de1.api.radio-browser.info',
    'https://at1.api.radio-browser.info',
    'https://fi1.api.radio-browser.info',
  ];

  /// Auto-heals a broken station URL on-demand using the open Radio Browser API
  /// across multiple redundant mirrors (zero backend required).
  Future<String?> resolveFallbackUrlFromRadioBrowser(RadioStation station) async {
    if (station.radioBrowserUuid.isEmpty) {
      return null;
    }
    final encodedUuid = Uri.encodeComponent(station.radioBrowserUuid);
    for (final host in _radioBrowserMirrors) {
      try {
        final uri = Uri.parse('$host/json/stations/byuuid/$encodedUuid');
        final response = await _http
            .get(uri, headers: const <String, String>{'User-Agent': 'RSSTuner/1.0'})
            .timeout(const Duration(seconds: 6));
        if (response.statusCode != 200) {
          continue;
        }
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is List && decoded.isNotEmpty && decoded.first is Map<String, dynamic>) {
          final first = decoded.first as Map<String, dynamic>;
          final resolved = (first['url_resolved'] as String? ?? '').trim();
          if (resolved.startsWith('http://') || resolved.startsWith('https://')) {
            return resolved;
          }
        }
      } catch (_) {
        // Try next Radio Browser mirror.
      }
    }
    return null;
  }

  Future<StationCatalog> _loadBundledCatalog() async {
    final raw = await _bundle.loadString('assets/data/stations.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return StationCatalog.fromJson(decoded);
  }
}
