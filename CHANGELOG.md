# Changelog

All notable changes to **RSS Tuner** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-29

### Added
- **Digital Neon Car-Stereo Receiver UI:**
  - Glowing LCD frequency display with RDS status indicators (`ON AIR • LIVE`, `STEREO`, codec), animated 12-bar Neon Spectrum / VU meter, and interactive 88–108 MHz FM scale ruler with glowing needle.
  - 6 customizable Neon theme presets (`RSS Cyber`, `Synthwave`, `Amber Car`, `Laser Blue`, `Phosphor`, `Crimson GT`) rendered as compact icon-only LED swatches.
  - Car-style 6-slot preset memory bar (`M1`–`M6`) with tap-to-tune and long-press-to-save persistence (2×3 grid on Desktop, sleek single-row 6-button strip on Mobile).
  - Zero-scroll top radio faceplate on Desktop/Web (`980×620` aligned two-column cockpit) and Mobile portrait (`375×667+`), isolating scrolling strictly to the station rack with a Neon-tinted scrollbar.
  - State selector (`Sul` | `RS` | `SC` | `PR`) paired with a compact Favorites toggle (`❤️`).
- **Curated Southern Brazil Catalog (40 Verified Live Stations — 100% HTTPS + CORS):**
  - **RS (15):** Grupo RBS (Rádio Gaúcha POA/Serra/Zona Sul/Santa Maria, Atlântida POA/Serra/Zona Sul/Santa Maria/Passo Fundo/Santa Cruz, Rádio 92 FM, 102.3 FM), Rádio Guaíba, BandNews FM POA, and Antena 1 POA.
  - **SC (13):** NSC Comunicação (Atlântida Floripa/Blumenau/Joinville/Criciúma/Chapecó, CBN Floripa, CBN Joinville, Itapema FM Floripa), Jovem Pan Floripa/Blumenau, Alpha FM Floripa, Rádio Magia FM, and Massa FM Blumenau.
  - **PR (12):** GRPCOM (98 FM Curitiba, Mundo Livre FM Curitiba/Maringá), CBN Curitiba, Ouro Verde FM Easy, 89 A Rádio Rock Curitiba, Massa FM Curitiba/Ponta Grossa, Rede T FM Paraná, Jovem Pan Maringá, Rádio Paiquerê Londrina, and Rádio Cidade Foz.
- **Zero-Backend Self-Healing Architecture:**
  - Multi-layer station resolver: bundled JSON (`schemaVersion: 3`) → local `SharedPreferences` cache → GitHub Pages `stations.json` (with downgrade protection) → async backup failover → Radio Browser API `byuuid` auto-heal across 3 redundant mirrors (`de1`, `at1`, `fi1`).
  - Daily GitHub Actions cron workflow (`.github/workflows/update-stations.yml`) running `tool/update_stations.dart` with deep 3-level stream byte verification and automatic GitHub Pages redeploy.
- **Cross-Platform & Automotive Audio:**
  - Desktop (Windows/Linux) full HLS + MPEG-TS + AAC + MP3 playback via `media_kit` (`libmpv`) with custom Unicode window title and 3D Neon `.ico` icon; macOS/Android/iOS native playback via `just_audio`.
  - Android Auto integration via `audio_service` (`MediaBrowserService` with `Favoritas`, `RS`, `SC`, `PR`, and `Todas` folders + `automotive_app_desc.xml`).
  - Apple CarPlay native template integration via `ios/Runner/CarPlaySceneDelegate.swift` (`CPListTemplate` + `CPNowPlayingTemplate`) and `MethodChannel`.
  - Web playback supporting both HLS (`.m3u8` via `hls.js`) and direct MP3/AAC streams (HTML5 `<audio>`) via `window.RssHlsBridge` + MediaSession API metadata.
- **CI/CD & Tests:**
  - Unit and widget test suite covering models, catalog sync/auto-heal, controller failover, desktop (`980×620`), and mobile (`375×667`) zero-scroll layouts, plus GitHub Actions CI & GitHub Pages workflows.
