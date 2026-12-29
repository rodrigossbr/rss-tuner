// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

const List<String> _radioBrowserMirrors = <String>[
  'https://de1.api.radio-browser.info',
  'https://at1.api.radio-browser.info',
  'https://fi1.api.radio-browser.info',
];

/// Zero-backend station stream validator & auto-healer executed by
/// `.github/workflows/update-stations.yml` (daily cron).
///
/// Deep-validates BOTH:
/// - HLS `.m3u8` master playlists -> inner `chunklist_*.m3u8` -> actual segment availability
/// - Direct live MP3/AAC streams (Triton Digital / Icecast) via streaming GET + live audio byte check
Future<void> main() async {
  final client = http.Client();
  final assetFile = File('assets/data/stations.json');
  final webFile = File('web/stations.json');

  try {
    final decoded = jsonDecode(await assetFile.readAsString()) as Map<String, dynamic>;
    final stations = (decoded['stations'] as List<dynamic>).cast<Map<String, dynamic>>();
    var changed = false;
    var healthyCount = 0;

    for (final station in stations) {
      final id = station['id'] as String? ?? 'unknown';
      final state = station['state'] as String? ?? 'RS';
      final primary = (station['streamUrl'] as String? ?? '').trim();
      final backups = ((station['backupUrls'] as List<dynamic>?) ?? <dynamic>[])
          .whereType<String>()
          .toList();
      final uuid = (station['radioBrowserUuid'] as String? ?? '').trim();

      if (await _isStreamHealthy(client, primary)) {
        healthyCount++;
        print('[OK] [$state] $id -> $primary');
        continue;
      }

      print('[WARN] [$state] Primary failed for $id ($primary). Checking backups...');
      var healed = false;

      for (final backup in backups) {
        if (await _isStreamHealthy(client, backup)) {
          print('[PROMOTED] [$state] $id -> $backup');
          station['streamUrl'] = backup;
          station['backupUrls'] = <String>[
            ...backups.where((u) => u != backup),
            primary,
          ];
          changed = true;
          healed = true;
          healthyCount++;
          break;
        }
      }

      if (!healed && uuid.isNotEmpty) {
        final resolved = await _queryRadioBrowser(client, uuid);
        if (resolved != null && await _isStreamHealthy(client, resolved)) {
          print('[HEALED via RadioBrowser] [$state] $id -> $resolved');
          if (resolved != primary) {
            station['streamUrl'] = resolved;
            if (!backups.contains(primary)) {
              station['backupUrls'] = <String>[...backups, primary];
            }
            changed = true;
          }
          healthyCount++;
        } else {
          print('[FAIL] [$state] Could not auto-heal $id');
        }
      }
    }

    if (changed) {
      decoded['updatedAt'] = DateTime.now().toUtc().toIso8601String();
      const encoder = JsonEncoder.withIndent('  ');
      final formatted = '${encoder.convert(decoded)}\n';
      await assetFile.writeAsString(formatted);
      await webFile.writeAsString(formatted);
      print('Catalog updated ($healthyCount/${stations.length} healthy) and synced to assets/data/stations.json and web/stations.json.');
    } else {
      print('All $healthyCount/${stations.length} streams verified healthy (deep check). No catalog changes needed.');
    }
  } finally {
    client.close();
  }
}

Future<bool> _isStreamHealthy(http.Client client, String url) async {
  if (url.isEmpty) {
    return false;
  }
  try {
    final uri = Uri.parse(url);
    final isHls = url.toLowerCase().contains('.m3u8');

    if (isHls) {
      final res = await client
          .get(uri, headers: const <String, String>{'User-Agent': 'RSSTuner/1.0'})
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200 || !res.body.contains('#EXTM3U')) {
        return false;
      }

      final body = res.body;
      final baseUri = res.request?.url ?? uri;

      // Master playlist -> must resolve and validate inner chunklist_*.m3u8 too!
      if (!body.contains('#EXTINF')) {
        final nextLine = _firstMediaLine(body);
        if (nextLine.isEmpty) {
          return false;
        }
        final chunkUri = baseUri.resolve(nextLine);
        final chunkRes = await client
            .get(chunkUri, headers: const <String, String>{'User-Agent': 'RSSTuner/1.0'})
            .timeout(const Duration(seconds: 8));
        if (chunkRes.statusCode != 200 || !chunkRes.body.contains('#EXTM3U')) {
          return false;
        }
        // Confirm at least one segment is reachable
        final segLine = _firstMediaLine(chunkRes.body);
        if (segLine.isEmpty) {
          return false;
        }
        final segBase = chunkRes.request?.url ?? chunkUri;
        final segUri = segBase.resolve(segLine);
        return await _probeLiveBytes(client, segUri);
      }

      return true;
    }

    // Direct continuous audio stream (MP3 / AAC / Icecast / Triton Digital)
    return await _probeLiveBytes(client, uri);
  } catch (_) {
    return false;
  }
}

String _firstMediaLine(String playlist) {
  return playlist
      .split('\n')
      .map((line) => line.trim())
      .firstWhere(
        (line) => line.isNotEmpty && !line.startsWith('#'),
        orElse: () => '',
      );
}

Future<bool> _probeLiveBytes(http.Client client, Uri uri) async {
  try {
    final request = http.Request('GET', uri)
      ..headers['User-Agent'] = 'RSSTuner/1.0';
    final streamed = await client.send(request).timeout(const Duration(seconds: 8));
    if (streamed.statusCode != 200) {
      await streamed.stream.drain<void>();
      return false;
    }

    final completer = Completer<bool>();
    late final StreamSubscription<List<int>> sub;
    sub = streamed.stream.listen(
      (chunk) {
        if (chunk.isNotEmpty && !completer.isCompleted) {
          completer.complete(true);
          unawaited(sub.cancel());
        }
      },
      onError: (_) {
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      },
      onDone: () {
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      },
      cancelOnError: true,
    );

    return await completer.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () {
        unawaited(sub.cancel());
        return false;
      },
    );
  } catch (_) {
    return false;
  }
}

Future<String?> _queryRadioBrowser(http.Client client, String uuid) async {
  final encodedUuid = Uri.encodeComponent(uuid);
  for (final host in _radioBrowserMirrors) {
    try {
      final uri = Uri.parse('$host/json/stations/byuuid/$encodedUuid');
      final res = await client
          .get(uri, headers: const <String, String>{'User-Agent': 'RSSTuner/1.0'})
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) {
        continue;
      }
      final list = jsonDecode(utf8.decode(res.bodyBytes));
      if (list is List && list.isNotEmpty && list.first is Map<String, dynamic>) {
        final resolved = ((list.first as Map<String, dynamic>)['url_resolved'] as String? ?? '').trim();
        if (resolved.startsWith('http://') || resolved.startsWith('https://')) {
          return resolved;
        }
      }
    } catch (_) {
      // Try next mirror.
    }
  }
  return null;
}
