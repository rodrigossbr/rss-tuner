<div align="center">
  <img src="./docs/logo-with-name.png" alt="RSS Tuner" width="240" />
  <h1>RSS Tuner</h1>
  <p><strong>Cross-Platform Neon Digital Radio Receiver for Southern Brazil (RS, SC &amp; PR) — 40 Verified Live Stations, Customizable Neon Themes, Android Auto, Apple CarPlay &amp; Zero-Backend Auto-Updating Streams</strong></p>

  <p><a href="./README.pt-br.md">Leia em Português (PT-BR)</a></p>

  [![Version](https://img.shields.io/badge/Version-1.0.0-brightgreen?style=flat-square)](./CHANGELOG.md)
  [![Live Demo](https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-0284c7?style=flat-square&logo=githubpages&logoColor=white)](https://rodrigossbr.github.io/rss-tuner/?lang=en)
  [![CI](https://img.shields.io/github/actions/workflow/status/rodrigossbr/rss-tuner/ci.yml?branch=master&style=flat-square&logo=githubactions&logoColor=white&label=CI)](https://github.com/rodrigossbr/rss-tuner/actions/workflows/ci.yml)
  [![Auto-Sync](https://img.shields.io/github/actions/workflow/status/rodrigossbr/rss-tuner/update-stations.yml?branch=master&style=flat-square&logo=githubactions&logoColor=white&label=Stream%20Auto-Sync)](https://github.com/rodrigossbr/rss-tuner/actions/workflows/update-stations.yml)
  [![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev/)
  [![License](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](./LICENSE)
</div>

---

> [!IMPORTANT]
> **About this project:** **RSS Tuner** is an open-source Flutter streaming radio application modeled after a **modern digital car-stereo / Hi-Fi receiver** with customizable **Neon color presets**, a **Southern Brazil state selector (`Sul` / `RS` / `SC` / `PR`)**, and a **100% Zero-Backend self-healing stream catalog** pre-configured with **40 verified live stations** across **Rio Grande do Sul, Santa Catarina, and Paraná** (100% HTTPS + CORS + live audio bytes verified).

> [!NOTE]
> **Trademark Notice:** **RSS Tuner** is an independent open-source streaming player. Station names, frequencies, and live audio broadcasts belong to **Grupo RBS**, **NSC Comunicação**, **GRPCOM**, and their respective broadcasters; this project only tunes publicly available official streams.

---

## 🚀 Key Features

- **Digital Neon Receiver UI:**
  - Glowing LCD frequency readout, RDS-style status badges (`ON AIR • LIVE`, `STEREO`, codec), live signal indicator, and animated 12-bar Neon Spectrum / VU meter.
  - Interactive **88–108 MHz FM scale ruler** with animated glowing tuning needle.
  - **6 Switchable Neon Presets** (compact LED color swatches): `RSS Cyber`, `Synthwave`, `Amber Car`, `Laser Blue`, `Phosphor`, and `Crimson GT`.
  - **Car-Style Preset Memory Bar (`M1`–`M6`):** tap to tune immediately, long-press to store the active station.
  - **Zero-scroll top faceplate** on both Desktop/Web (`980×620` symmetric cockpit) and Mobile (compact single-row `M1`–`M6` strip), with scroll isolated exclusively to the station list + **Favorites toggle (`❤️`)** and **State selector (`Sul` | `RS` | `SC` | `PR`)**.
- **Zero-Backend Auto-Updating Links:**
  - Daily GitHub Actions cron job (`07:00 UTC`) runs `tool/update_stations.dart`, performs deep 3-level validation (HLS master → `chunklist` → real `.ts` segment bytes, plus live byte checks on MP3/AAC streams), heals broken links automatically via 3 redundant **Radio Browser API** mirrors, and republishes `stations.json` to GitHub Pages.
  - Runtime resilience: **Bundled catalog → Local cache → GitHub Pages live feed (with downgrade protection) → Async backup failover → Radio Browser `byuuid` auto-heal**.
- **Cross-Platform & Automotive Audio:**
  - **Desktop (Windows / Linux / macOS):** `media_kit` (`libmpv` full HLS + MPEG-TS + AAC + MP3 native decoding on Windows/Linux) and `just_audio` (AVPlayer on macOS).
  - **Android & Android Auto:** `audio_service` (`BaseAudioHandler` exposing `getChildren` browse tree, `playFromMediaId`, and steering-wheel `skipToNext`/`skipToPrevious`) + `automotive_app_desc.xml`.
  - **iOS & Apple CarPlay:** Native Swift `CarPlaySceneDelegate` (`CPListTemplate` + `CPNowPlayingTemplate`) bridged to Flutter via `MethodChannel` + `UIBackgroundModes: [audio]`.
  - **Web (GitHub Pages):** Direct live playback via `hls.js` (HLS `.m3u8`) and native HTML5 `<audio>` (MP3/AAC) through `window.RssHlsBridge` + MediaSession API lock-screen controls.

---

## 🏗️ Zero-Backend Self-Healing Architecture

```mermaid
flowchart LR
    CRON["GitHub Actions Cron\n(Daily 07:00 UTC)\ntool/update_stations.dart"] -->|"Deep-probe live bytes\n(HLS chunklist + MP3/AAC)"| CDN["Official RS / SC / PR CDNs\n(rbsdirect / streamtheworld / azioncdn)"]
    CRON -->|"Auto-heal dead URLs"| RB["Radio Browser API\n(de1 / at1 / fi1 mirrors)"]
    CRON -->|"Auto-commit & publish"| GHP["GitHub Pages\nstations.json"]

    GHP -->|"Background sync\n(zero backend)"| APP["RSS Tuner App\n(Flutter Single Codebase)"]
    LOCAL["Bundled JSON +\nSharedPreferences Cache"] --> APP
    RB -.->|"Runtime last-resort\nfailover (byuuid)"| APP

    APP --> WEB["Web\n(hls.js + HTML5 Audio + MediaSession)"]
    APP --> DESK["Desktop\n(Windows / Linux media_kit\nmacOS just_audio)"]
    APP --> AND["Android + Android Auto\n(audio_service MediaBrowser)"]
    APP --> IOS["iOS + Apple CarPlay\n(CarPlaySceneDelegate Swift)"]
```

---

## 📻 Pre-Configured Catalog (40 Verified Live Stations — RS, SC & PR)

### Rio Grande do Sul — `RS` (15 Stations: Grupo RBS, Guaíba, BandNews, Antena 1)
- **Grupo RBS (12):** Rádio Gaúcha (POA 93.7, Serra 102.7, Zona Sul 102.1, Santa Maria 105.7), Atlântida FM (POA 94.3, Serra 105.7, Zona Sul 95.3, Santa Maria 94.3, Passo Fundo 97.1, Santa Cruz 93.3), Rádio 92 FM (92.1) and 102.3 FM.
- **Additional RS Leaders (3):** Rádio Guaíba (101.3 FM), BandNews FM POA (99.3 FM) and Antena 1 POA (89.3 FM).

### Santa Catarina — `SC` (13 Stations: NSC Comunicação, Jovem Pan, Alpha, Magia, Massa)
- **NSC Comunicação (8):** Atlântida SC (Florianópolis 100.9, Blumenau 102.7, Joinville 104.3, Criciúma 97.3, Chapecó 99.3), CBN Floripa (90.3), CBN Joinville (95.3) and Itapema FM Floripa (93.7).
- **Additional SC Leaders (5):** Jovem Pan Floripa (101.7), Alpha FM Floripa (91.3), Rádio Magia FM (107.3), Jovem Pan Blumenau (88.7) and Massa FM Blumenau (103.5).

### Paraná — `PR` (12 Stations: GRPCOM, CBN, 89 Rock, Ouro Verde, Massa, Rede T, Paiquerê)
- **GRPCOM (3):** 98 FM Curitiba (98.9), Mundo Livre FM Curitiba (93.9) and Mundo Livre FM Maringá (102.5).
- **Additional PR Leaders (9):** CBN Curitiba (95.1), Ouro Verde FM Easy (105.5), 89 A Rádio Rock Curitiba (89.3), Massa FM Curitiba (97.7), Rede T FM Paraná (107.9), Jovem Pan Maringá (101.3), Rádio Paiquerê Londrina (91.7), Massa FM Ponta Grossa (101.1) and Rádio Cidade Foz (100.1).

---

## 🛠️ Running & Building Locally

### Prerequisites
- Flutter `3.50+` / Dart `3.14+`

### Commands

```bash
# Install dependencies
flutter pub get

# Static analysis (zero warnings)
flutter analyze

# Run unit & widget tests with coverage
flutter test --coverage

# Run on Desktop (Windows / macOS / Linux)
flutter run -d windows

# Run on Web (with live HLS & MP3/AAC playback)
flutter run -d chrome

# Run on Android / iOS
flutter run -d android
flutter run -d ios

# Manually probe & refresh the zero-backend station catalog
dart run tool/update_stations.dart

# Production Web build (GitHub Pages)
flutter build web --release --base-href /rss-tuner/
```

---

## 🚗 Android Auto & Apple CarPlay Notes

### Android Auto
- Already configured in `android/app/src/main/AndroidManifest.xml` (`MediaBrowserService` + `AudioServiceActivity`) and `android/app/src/main/res/xml/automotive_app_desc.xml`.
- To test locally with the official **Desktop Head Unit (DHU)**, enable *Unknown sources* in Android Auto Developer Settings on your phone and connect via ADB.

### Apple CarPlay
- Already wired with `ios/Runner/CarPlaySceneDelegate.swift` (`CPListTemplate` + `CPNowPlayingTemplate`), `ios/Runner/Info.plist` (`UIBackgroundModes: [audio]` + `CPTemplateApplicationSceneSessionRoleApplication`), and `lib/core/audio/carplay_bridge_service.dart`.
- **Important Apple Requirement:** To deploy to a physical iPhone with CarPlay, you must request the `com.apple.developer.carplay-audio` entitlement in your Apple Developer Account and enable it in `Runner.entitlements` inside Xcode before archiving.

<div align="center">
  <hr>
  <p>Developed with 💻 and ☕ by <strong>Rodrigo S. Santos</strong></p>
  <img src="https://img.shields.io/badge/Location-Imbé%2C%20RS-blue?style=flat-square&logo=googlemaps&logoColor=white" alt="Location">
  <a href="mailto:rodrigoss.br%40gmail.com" target="_blank">
    <img src="https://img.shields.io/badge/Email-rodrigoss.br%40gmail.com-green?style=flat-square&logo=gmail&logoColor=white" alt="Email">
  </a>
  <a href="./LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-yellow?style=flat-square&logo=opensourceinitiative&logoColor=white" alt="License: MIT">
  </a>
  <p>© 2026 All rights reserved.</p>
</div>
