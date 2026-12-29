<div align="center">
  <img src="./docs/logo-with-name.png" alt="RSS Tuner" width="240" />
  <h1>RSS Tuner</h1>
  <p><strong>Rádio Digital Neon Multiplataforma para a Região Sul (RS, SC e PR) — 40 Emissoras Verificadas ao Vivo, Temas Neon Personalizáveis, Android Auto, Apple CarPlay e Atualização Automática Zero-Backend</strong></p>

  <p><a href="./README.md">Read in English</a></p>

  [![Versão](https://img.shields.io/badge/Vers%C3%A3o-1.0.0-brightgreen?style=flat-square)](./CHANGELOG.md)
  [![Demo ao Vivo](https://img.shields.io/badge/Demo%20ao%20Vivo-GitHub%20Pages-0284c7?style=flat-square&logo=githubpages&logoColor=white)](https://rodrigossbr.github.io/rss-tuner/?lang=pt)
  [![CI](https://img.shields.io/github/actions/workflow/status/rodrigossbr/rss-tuner/ci.yml?branch=master&style=flat-square&logo=githubactions&logoColor=white&label=CI)](https://github.com/rodrigossbr/rss-tuner/actions/workflows/ci.yml)
  [![Auto-Sync](https://img.shields.io/github/actions/workflow/status/rodrigossbr/rss-tuner/update-stations.yml?branch=master&style=flat-square&logo=githubactions&logoColor=white&label=Auto-Sync%20Links)](https://github.com/rodrigossbr/rss-tuner/actions/workflows/update-stations.yml)
  [![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev/)
  [![Licença](https://img.shields.io/badge/Licen%C3%A7a-MIT-yellow.svg?style=flat-square)](./LICENSE)
</div>

---

> [!IMPORTANT]
> **Sobre este projeto:** O **RSS Tuner** é um aplicativo open-source de rádio digital por streaming desenvolvido em **Flutter**, inspirado em **aparelhos automotivos e receivers Hi-Fi digitais** com **cores Neon personalizáveis**, **seletor de estados da Região Sul (`Sul` / `RS` / `SC` / `PR`)** e uma arquitetura **100% Zero-Backend com atualização automática dos links** — pré-configurado com **40 emissoras líderes ao vivo** do **Rio Grande do Sul, Santa Catarina e Paraná** (100% HTTPS + CORS + bytes reais verificados).

> [!NOTE]
> **Aviso de Marcas:** **RSS Tuner** é um player open-source independente. Os nomes, frequências e transmissões das emissoras pertencem ao **Grupo RBS**, **NSC Comunicação**, **GRPCOM** e às respectivas rádios; o aplicativo apenas sintoniza os streams públicos oficiais.

---

## 🚀 Principais Recursos

- **Interface de Rádio Digital Neon:**
  - Display LCD brilhante com frequência em destaque, indicadores estilo RDS (`ON AIR • LIVE`, `STEREO`, codec), sinal ao vivo e analisador **Neon Spectrum / VU Meter** animado com 12 barras.
  - **Régua de sintonia FM interativa (88–108 MHz)** com agulha luminosa animada.
  - **6 Presets de Cores Neon** (botões LED compactos): `RSS Cyber`, `Synthwave`, `Amber Car`, `Laser Blue`, `Phosphor` e `Crimson GT`.
  - **Memórias Automotivas (`M1`–`M6`):** toque rápido para sintonizar, toque longo (segurar) para gravar a emissora atual no slot.
  - **Painel superior sem scroll** tanto no Desktop/Web (`980×620` simétrico) quanto no Mobile (faixa compacta de 6 botões `M1`–`M6`), com rolagem isolada exclusivamente na lista de estações + **toggle de Favoritas (`❤️`)** e **seletor de estado (`Sul` | `RS` | `SC` | `PR`)**.
- **Links Auto-Atualizáveis (Zero-Backend):**
  - Workflow diário no GitHub Actions (`07:00 UTC`) executa `tool/update_stations.dart`, realiza validação profunda em 3 níveis (HLS master → `chunklist` → bytes reais do segmento `.ts`, além de bytes reais em streams MP3/AAC), recupera automaticamente links quebrados via 3 espelhos redundantes da **Radio Browser API** e republica o `stations.json` no GitHub Pages.
  - Resiliência em tempo real: **Catálogo embarcado → Cache local → Feed ao vivo no GitHub Pages (com trava contra downgrade) → Failover assíncrono de backups → Auto-cura `byuuid` na Radio Browser API**.
- **Áudio Multiplataforma & Automotivo:**
  - **Desktop (Windows / Linux / macOS):** `media_kit` (`libmpv` completo com decodificação nativa HLS + MPEG-TS + AAC + MP3 no Windows/Linux) e `just_audio` (AVPlayer no macOS).
  - **Android & Android Auto:** `audio_service` (`BaseAudioHandler` com árvore de navegação `getChildren`, `playFromMediaId` e comandos de volante `skipToNext`/`skipToPrevious`) + `automotive_app_desc.xml`.
  - **iOS & Apple CarPlay:** `CarPlaySceneDelegate.swift` nativo (`CPListTemplate` + `CPNowPlayingTemplate`) conectado ao Flutter via `MethodChannel` + áudio em background (`UIBackgroundModes: [audio]`).
  - **Web (GitHub Pages):** Reprodução ao vivo direto no navegador via `hls.js` (HLS `.m3u8`) e `<audio>` HTML5 nativo (MP3/AAC) pela ponte `window.RssHlsBridge` + controles de mídia via MediaSession API.

---

## 🏗️ Arquitetura Zero-Backend & Auto-Recuperação

```mermaid
flowchart LR
    CRON["GitHub Actions Cron\n(Diário 07:00 UTC)\ntool/update_stations.dart"] -->|"Validação profunda de bytes\n(HLS chunklist + MP3/AAC)"| CDN["CDNs Oficiais RS / SC / PR\n(rbsdirect / streamtheworld / azioncdn)"]
    CRON -->|"Auto-cura links mortos"| RB["Radio Browser API\n(espelhos de1 / at1 / fi1)"]
    CRON -->|"Commit automático & publica"| GHP["GitHub Pages\nstations.json"]

    GHP -->|"Sync em background\n(sem backend)"| APP["App RSS Tuner\n(Base Única Flutter)"]
    LOCAL["JSON Embarcado +\nCache SharedPreferences"] --> APP
    RB -.->|"Fallback em runtime\n(byuuid)"| APP

    APP --> WEB["Web\n(hls.js + HTML5 Audio + MediaSession)"]
    APP --> DESK["Desktop\n(Windows / Linux media_kit\nmacOS just_audio)"]
    APP --> AND["Android + Android Auto\n(audio_service MediaBrowser)"]
    APP --> IOS["iOS + Apple CarPlay\n(CarPlaySceneDelegate Swift)"]
```

---

## 📻 Catálogo Região Sul (40 Emissoras Verificadas — RS, SC & PR)

### Rio Grande do Sul — `RS` (15 Emissoras: Grupo RBS, Guaíba, BandNews, Antena 1)
- **Grupo RBS (12):** Rádio Gaúcha (POA 93.7, Serra 102.7, Zona Sul 102.1, Santa Maria 105.7), Atlântida FM (POA 94.3, Serra 105.7, Zona Sul 95.3, Santa Maria 94.3, Passo Fundo 97.1, Santa Cruz 93.3), Rádio 92 FM (92.1) e 102.3 FM.
- **Outras líderes do RS (3):** Rádio Guaíba (101.3 FM), BandNews FM POA (99.3 FM) e Antena 1 POA (89.3 FM).

### Santa Catarina — `SC` (13 Emissoras: NSC Comunicação, Jovem Pan, Alpha, Magia, Massa)
- **NSC Comunicação (8):** Atlântida SC (Florianópolis 100.9, Blumenau 102.7, Joinville 104.3, Criciúma 97.3, Chapecó 99.3), CBN Floripa (90.3), CBN Joinville (95.3) e Itapema FM Floripa (93.7).
- **Outras líderes de SC (5):** Jovem Pan Floripa (101.7), Alpha FM Floripa (91.3), Rádio Magia FM (107.3), Jovem Pan Blumenau (88.7) e Massa FM Blumenau (103.5).

### Paraná — `PR` (12 Emissoras: GRPCOM, CBN, 89 Rock, Ouro Verde, Massa, Rede T, Paiquerê)
- **GRPCOM (3):** 98 FM Curitiba (98.9), Mundo Livre FM Curitiba (93.9) e Mundo Livre FM Maringá (102.5).
- **Outras líderes do PR (9):** CBN Curitiba (95.1), Ouro Verde FM Easy (105.5), 89 A Rádio Rock Curitiba (89.3), Massa FM Curitiba (97.7), Rede T FM Paraná (107.9), Jovem Pan Maringá (101.3), Rádio Paiquerê Londrina (91.7), Massa FM Ponta Grossa (101.1) e Rádio Cidade Foz (100.1).

---

## 🛠️ Executando e Compilando Localmente

### Pré-requisitos
- Flutter `3.50+` / Dart `3.14+`

### Comandos

```bash
# Instalar dependências
flutter pub get

# Análise estática (zero alertas)
flutter analyze

# Executar testes unitários e de widget com cobertura
flutter test --coverage

# Executar no Desktop (Windows / macOS / Linux)
flutter run -d windows

# Executar na Web (com reprodução ao vivo HLS e MP3/AAC)
flutter run -d chrome

# Executar no Android / iOS
flutter run -d android
flutter run -d ios

# Validar e atualizar manualmente o catálogo de streams (zero-backend)
dart run tool/update_stations.dart

# Build de produção Web (GitHub Pages)
flutter build web --release --base-href /rss-tuner/
```

---

## 🚗 Notas sobre Android Auto & Apple CarPlay

### Android Auto
- Já configurado em `android/app/src/main/AndroidManifest.xml` (`MediaBrowserService` + `AudioServiceActivity`) e `android/app/src/main/res/xml/automotive_app_desc.xml`.
- Para testar localmente com o **Desktop Head Unit (DHU)** oficial do Google, habilite *Fontes desconhecidas* nas Configurações de Desenvolvedor do Android Auto no celular e conecte via ADB.

### Apple CarPlay
- Já integrado com `ios/Runner/CarPlaySceneDelegate.swift` (`CPListTemplate` + `CPNowPlayingTemplate`), `ios/Runner/Info.plist` (`UIBackgroundModes: [audio]` + `CPTemplateApplicationSceneSessionRoleApplication`) e `lib/core/audio/carplay_bridge_service.dart`.
- **Requisito oficial da Apple:** Para publicar ou instalar em iPhone físico com CarPlay, é necessário solicitar a permissão `com.apple.developer.carplay-audio` no portal Apple Developer e ativá-la no arquivo `Runner.entitlements` pelo Xcode antes do archive.

<div align="center">
  <hr>
  <p>Desenvolvido com 💻 e ☕ por <strong>Rodrigo S. Santos</strong></p>
  <img src="https://img.shields.io/badge/Local-Imbé%2C%20RS-blue?style=flat-square&logo=googlemaps&logoColor=white" alt="Local">
  <a href="mailto:rodrigoss.br%40gmail.com" target="_blank">
    <img src="https://img.shields.io/badge/Email-rodrigoss.br%40gmail.com-green?style=flat-square&logo=gmail&logoColor=white" alt="Email">
  </a>
  <a href="./LICENSE">
    <img src="https://img.shields.io/badge/Licen%C3%A7a-MIT-yellow?style=flat-square&logo=opensourceinitiative&logoColor=white" alt="Licença: MIT">
  </a>
  <p>© 2026 Todos os direitos reservados.</p>
</div>
