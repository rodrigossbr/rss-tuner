# AGENTS.md — RSS Tuner

Guidance for AI coding agents and contributors working in `rss-tuner`.

## Project Overview

**RSS Tuner** is a cross-platform Flutter streaming digital radio receiver (Desktop, Android, Android Auto, iOS, Apple CarPlay, and Web) with customizable neon themes, a Southern Brazil state selector (`Sul` / `RS` / `SC` / `PR`), and a **zero-backend auto-updating stream catalog** pre-loaded with **40 verified live stations** across **Rio Grande do Sul (15), Santa Catarina (13), and Paraná (12)** (100% HTTPS + CORS + live audio bytes verified).

## Architecture & Conventions

- **Default branch:** `master`.
- **Zero-Backend Catalog Sync:**
  - Bundled fallback: `assets/data/stations.json` (`schemaVersion: 3`, mirrored to `web/stations.json`).
  - Remote live feed: GitHub Pages (`https://rodrigossbr.github.io/rss-tuner/stations.json`).
  - Automated daily validation & self-healing: `.github/workflows/update-stations.yml` runs `dart run tool/update_stations.dart`, performs deep 3-level validation (HLS master → `chunklist` → real `.ts` bytes, plus live byte checks on MP3/AAC streams), heals dead URLs across 3 Radio Browser API mirrors (`de1`, `at1`, `fi1`), and triggers GitHub Pages redeploy automatically.
  - Runtime self-healing: `StationCatalogService` caches remote updates with downgrade protection (never overwrites a newer bundled `schemaVersion`/`updatedAt`), and `TunerController` performs both synchronous and asynchronous backup failover plus Radio Browser `byuuid` auto-heal.
- **Cross-Platform Audio Engine (`lib/core/audio/`):**
  - Conditional exports select `radio_audio_engine_io.dart` (`media_kit` full `libmpv` via `media_kit_libs_windows_video`/`media_kit_libs_linux` on Desktop; `just_audio` + `audio_service` with `RS`/`SC`/`PR`/Favorites folders for Android Auto on mobile/macOS) and `radio_audio_engine_web.dart` (`dart:js_interop` → `window.RssHlsBridge` supporting both `hls.js` and HTML5 `<audio>` for MP3/AAC on Web).
  - Apple CarPlay bridges via `MethodChannel('dev.rodrigossbr.rss_tuner/carplay')` to `ios/Runner/CarPlaySceneDelegate.swift`.
- **UI & Visual Identity:**
  - Zero-scroll top radio faceplate on both Desktop (`980×620` symmetric cockpit) and Mobile (`compact` single-row `M1`–`M6` strip); scroll is strictly isolated to `StationRackList` (`expect(find.byType(Scrollable), findsOneWidget)`).
  - Default theme `RSS Cyber` uses Cobalt `#1D4ED8`, Cyan `#0EA5E9`, and Emerald `#10B981` over a deep carbon chassis (`#05070E`). All 6 neon themes live in `lib/core/models/neon_theme_preset.dart`.
- **Brand / Trademark Caution:** Keep product branding strictly as **RSS Tuner**; station names belong to their respective broadcasters (Grupo RBS, NSC Comunicação, GRPCOM, etc.) and are presented as a curated public-stream catalog.

## Verification Commands

```bash
flutter pub get
flutter analyze
flutter test --coverage
flutter build web --release --base-href /rss-tuner/
dart run tool/update_stations.dart
```
