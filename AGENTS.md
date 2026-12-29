# AGENTS.md — RSS Tuner

Guidance for AI coding agents and contributors working in `rss-tuner`.

## Project Overview

**RSS Tuner** is a cross-platform Flutter streaming digital radio receiver (Desktop, Android, Android Auto, iOS, Apple CarPlay, and Web) with customizable neon themes and a **zero-backend auto-updating stream catalog** pre-loaded with all **13 Grupo RBS radio stations** in Rio Grande do Sul, Brazil.

## Architecture & Conventions

- **Default branch:** `master`.
- **Zero-Backend Catalog Sync:**
  - Bundled fallback: `assets/data/stations.json` (mirrored to `web/stations.json`).
  - Remote live feed: GitHub Pages (`https://rodrigossbr.github.io/rss-tuner/stations.json`).
  - Automated daily validation & self-healing: `.github/workflows/update-stations.yml` runs `dart run tool/update_stations.dart`, probes HLS `.m3u8` manifests, heals dead URLs via Radio Browser API (`de1.api.radio-browser.info`), and commits changes automatically.
  - Runtime self-healing: `StationCatalogService` caches the remote JSON in `SharedPreferences` and falls back to Radio Browser API `byuuid` lookup on playback failure.
- **Cross-Platform Audio Engine (`lib/core/audio/`):**
  - Conditional exports select `radio_audio_engine_io.dart` (`just_audio` + `just_audio_media_kit` + `audio_service` for Android Auto) on native targets and `radio_audio_engine_web.dart` (`dart:js_interop` -> `window.RssHlsBridge` powered by `hls.js`) on Web.
  - Apple CarPlay bridges via `MethodChannel('dev.rodrigossbr.rss_tuner/carplay')` to `ios/Runner/CarPlaySceneDelegate.swift`.
- **Visual Identity:**
  - Default theme `RSS Cyber` uses Cobalt `#1D4ED8`, Cyan `#0EA5E9`, and Emerald `#10B981` over a deep carbon chassis (`#05070E`).
  - All 6 neon themes are defined in `lib/core/models/neon_theme_preset.dart`.
- **Brand / Trademark Caution:** Keep product branding strictly as **RSS Tuner**; Grupo RBS station names belong to their respective broadcasters and are presented as a curated public-stream preset catalog.

## Verification Commands

```bash
flutter pub get
flutter analyze
flutter test --coverage
flutter build web --release --base-href /rss-tuner/
dart run tool/update_stations.dart
```
