<div align="center">

<img src="./docs/logo-with-name.png" alt="RSS Tuner" width="240" />

**Cross-Platform Neon Digital Radio Receiver with Zero-Backend Auto-Updating Streams**

[![Live Demo](https://img.shields.io/badge/Live_Demo-GitHub_Pages-0EA5E9?style=flat-square&logo=githubpages&logoColor=white)](https://rodrigossbr.github.io/rss-tuner/)
[![CI](https://img.shields.io/github/actions/workflow/status/rodrigossbr/rss-tuner/ci.yml?branch=master&style=flat-square&logo=githubactions&logoColor=white&label=CI)](https://github.com/rodrigossbr/rss-tuner/actions/workflows/ci.yml)
[![Auto-Sync](https://img.shields.io/github/actions/workflow/status/rodrigossbr/rss-tuner/update-stations.yml?branch=master&style=flat-square&logo=githubactions&logoColor=white&label=Stream%20Auto-Sync)](https://github.com/rodrigossbr/rss-tuner/actions/workflows/update-stations.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-10B981?style=flat-square)](./LICENSE)

[🇺🇸 English](./README.md) • [🇧🇷 Português](./README.pt-br.md)

</div>

---

## ✨ Overview

**RSS Tuner** is an open-source Flutter streaming radio application modeled after a **modern digital car-stereo / Hi-Fi receiver** with customizable **Neon color presets**, an **RS / SC state selector**, and a **100% Zero-Backend self-healing stream catalog** pre-configured with all **20 live stations** from **Grupo RBS (RS)** and **NSC Comunicação (SC)**.

Designed from a single Flutter codebase to run across **Desktop (Windows, macOS, Linux), Android, Android Auto, iOS, Apple CarPlay, and Web (GitHub Pages)** — with zero servers to maintain and zero hosting costs.

> [!NOTE]
> **Trademark Notice:** **RSS Tuner** is an independent open-source streaming player. Station names, frequencies, and live audio broadcasts belong to **Grupo RBS** and their respective broadcasters; this project only tunes publicly available official HLS streams.

---

## 🚀 Key Features

- **Digital Neon Receiver UI:**
  - Glowing LCD frequency readout, RDS-style status badges (`STEREO`, `HLS LIVE`, `AUTO-SYNC`), live signal indicator, and animated 12-bar Neon Spectrum / VU meter.
  - Interactive **88–108 MHz FM scale ruler** with animated glowing tuning needle.
  - **6 Switchable Neon Presets:** `RSS Cyber` (default Cobalt/Cyan/Emerald), `Synthwave`, `Amber Stereo`, `Laser Blue`, `Matrix Green`, and `Crimson Drive`.
  - **Car-Style Preset Memory Bar (`M1`–`M6`):** tap to tune immediately, long-press to store the active station.
  - Responsive layout switching seamlessly between Desktop/Web Cockpit view and Mobile compact stack, with network filters and favorites persistence.
- **Zero-Backend Auto-Updating Links:**
  - Daily GitHub Actions cron job (`07:00 UTC`) runs `tool/update_stations.dart`, probes every HLS `.m3u8` stream, heals broken links automatically via the **Radio Browser API**, and republishes `stations.json` to GitHub Pages.
  - Runtime resilience: **Bundled catalog → Local cache → GitHub Pages live feed → Radio Browser `byuuid` fallback** when a stream drops.
- **Cross-Platform & Automotive Audio:**
  - **Desktop (Windows / Linux / macOS):** `media_kit` (`libmpv` full HLS + MPEG-TS + AAC native decoding on Windows/Linux) and `just_audio` (AVPlayer on macOS).
  - **Android & Android Auto:** `audio_service` (`BaseAudioHandler` exposing `getChildren` browse tree, `playFromMediaId`, and steering-wheel `skipToNext`/`skipToPrevious`) + `automotive_app_desc.xml`.
  - **iOS & Apple CarPlay:** Native Swift `CarPlaySceneDelegate` (`CPListTemplate` + `CPNowPlayingTemplate`) bridged to Flutter via `MethodChannel` + `UIBackgroundModes: [audio]`.
  - **Web (GitHub Pages):** Direct live HLS playback via `hls.js` JS-Interop bridge (`window.RssHlsBridge`) + MediaSession API lock-screen controls.

---

## 🏗️ Zero-Backend Self-Healing Architecture

```mermaid
flowchart LR
    CRON["GitHub Actions Cron\n(Daily 07:00 UTC)\ntool/update_stations.dart"] -->|"Probe HLS .m3u8\n(HTTP 200 + #EXTM3U)"| CDN["Official RBS HLS CDNs\n(rbsdirect / azioncdn)"]
    CRON -->|"Auto-heal dead URLs"| RB["Radio Browser API\n(de1.api.radio-browser.info)"]
    CRON -->|"Auto-commit & publish"| GHP["GitHub Pages\nstations.json"]

    GHP -->|"Background sync\n(zero backend)"| APP["RSS Tuner App\n(Flutter Single Codebase)"]
    LOCAL["Bundled JSON +\nSharedPreferences Cache"] --> APP
    RB -.->|"Runtime last-resort\nfailover (byuuid)"| APP

    APP --> WEB["Web\n(hls.js + MediaSession)"]
    APP --> DESK["Desktop\n(Windows / macOS / Linux\njust_audio_media_kit)"]
    APP --> AND["Android + Android Auto\n(audio_service MediaBrowser)"]
    APP --> IOS["iOS + Apple CarPlay\n(CarPlaySceneDelegate Swift)"]
```

---

## 📻 Pre-Configured Catalog (20 Live Stations — RS & SC)

### Rio Grande do Sul — Grupo RBS (12 Stations)
| Network | Station | City / Region | Frequency | Format |
| :--- | :--- | :--- | :--- | :--- |
| **Gaúcha** | Rádio Gaúcha Porto Alegre | Porto Alegre | `93.7 FM` | HLS |
| **Gaúcha** | Rádio Gaúcha Serra | Caxias do Sul | `102.7 FM` | HLS |
| **Gaúcha** | Rádio Gaúcha Zona Sul | Rio Grande / Pelotas | `102.1 FM` | HLS |
| **Gaúcha** | Rádio Gaúcha Santa Maria | Santa Maria | `105.7 FM` | HLS |
| **Atlântida** | Atlântida FM POA | Porto Alegre | `94.3 FM` | HLS |
| **Atlântida** | Atlântida Serra | Caxias do Sul | `105.7 FM` | HLS |
| **Atlântida** | Atlântida Zona Sul | Pelotas / Rio Grande | `95.3 FM` | HLS |
| **Atlântida** | Atlântida Santa Maria | Santa Maria | `94.3 FM` | HLS |
| **Atlântida** | Atlântida Passo Fundo | Passo Fundo | `97.1 FM` | HLS |
| **Atlântida** | Atlântida Santa Cruz | Santa Cruz do Sul | `93.3 FM` | HLS |
| **92 FM** | Rádio 92 FM | Porto Alegre | `92.1 FM` | HLS |
| **102.3 FM** | 102.3 FM | Porto Alegre | `102.3 FM` | HLS |

### Santa Catarina — NSC Comunicação (8 Stations)
| Network | Station | City / Region | Frequency | Format |
| :--- | :--- | :--- | :--- | :--- |
| **Atlântida** | Atlântida Florianópolis | Florianópolis | `100.9 FM` | MP3 / HLS |
| **Atlântida** | Atlântida Blumenau | Blumenau | `102.7 FM` | MP3 / HLS |
| **Atlântida** | Atlântida Joinville | Joinville | `104.3 FM` | MP3 / HLS |
| **Atlântida** | Atlântida Criciúma | Criciúma | `97.3 FM` | MP3 / AAC |
| **Atlântida** | Atlântida Chapecó | Chapecó | `99.3 FM` | MP3 / AAC |
| **CBN** | CBN Floripa | Florianópolis | `90.3 FM` | MP3 / HLS |
| **CBN** | CBN Joinville | Joinville | `95.3 FM` | MP3 / HLS |
| **Itapema** | Itapema FM Floripa | Florianópolis | `93.7 FM` | MP3 / HLS |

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

# Run on Web (with live hls.js playback)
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

---

## 📄 License

Licensed under the [MIT License](./LICENSE) — Copyright © 2026 **Rodrigo S. Santos**.
