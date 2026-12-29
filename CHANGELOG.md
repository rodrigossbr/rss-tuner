# Changelog

All notable changes to **RSS Tuner** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-29

### Added
- **Digital Neon Car-Stereo Receiver UI:**
  - Glowing LCD frequency display with RDS status indicators (`STEREO`, `HLS LIVE`, `AUTO-SYNC`, `SIGNAL`).
  - Animated 12-bar Neon Spectrum / VU meter and interactive 88–108 MHz FM scale ruler with glowing needle.
  - 6 customizable Neon theme presets (`RSS Cyber`, `Synthwave`, `Amber Stereo`, `Laser Blue`, `Matrix Green`, `Crimson Drive`).
  - Car-style 6-slot preset memory bar (`M1`–`M6`) with tap-to-tune and long-press-to-save persistence.
  - Responsive cockpit layout for Desktop/Web wide screens and compact Mobile screens, plus network filters and favorites.
- **Complete Grupo RBS Catalog (13 Live HLS Stations):**
  - Rádio Gaúcha (Porto Alegre, Serra, Zona Sul, Santa Maria), Atlântida (Porto Alegre, Serra, Zona Sul, Santa Maria, Passo Fundo, Santa Cruz), 92 FM, 102.3 FM, and Rádio Farroupilha.
- **Zero-Backend Self-Healing Architecture:**
  - Multi-layer station resolver: bundled JSON → local `SharedPreferences` cache → GitHub Pages `stations.json` → Radio Browser API `byuuid` auto-heal.
  - Daily GitHub Actions cron workflow (`.github/workflows/update-stations.yml`) running `tool/update_stations.dart` to probe and heal stream links automatically.
- **Cross-Platform & Automotive Audio:**
  - Native audio with `just_audio` + `just_audio_media_kit` (Windows/Linux/macOS/Android/iOS).
  - Android Auto integration via `audio_service` (`MediaBrowserService` + `automotive_app_desc.xml`).
  - Apple CarPlay native template integration via `ios/Runner/CarPlaySceneDelegate.swift` (`CPListTemplate` + `CPNowPlayingTemplate`) and `MethodChannel`.
  - Web HLS playback via `hls.js` interop bridge (`web/index.html`) + MediaSession API metadata.
- **CI/CD & Tests:**
  - Unit and widget test suite (`test/core/*` and `test/ui/*`) plus GitHub Actions CI and GitHub Pages live web deployment workflows.
