<div align="center">

<img src="./docs/logo-with-name.png" alt="RSS Tuner" width="240" />

**Rádio Digital Neon Multiplataforma com Atualização Automática de Streams (Zero-Backend)**

[![Demo ao Vivo](https://img.shields.io/badge/Demo_ao_Vivo-GitHub_Pages-0EA5E9?style=flat-square&logo=githubpages&logoColor=white)](https://rodrigossbr.github.io/rss-tuner/)
[![CI](https://img.shields.io/github/actions/workflow/status/rodrigossbr/rss-tuner/ci.yml?branch=master&style=flat-square&logo=githubactions&logoColor=white&label=CI)](https://github.com/rodrigossbr/rss-tuner/actions/workflows/ci.yml)
[![Auto-Sync](https://img.shields.io/github/actions/workflow/status/rodrigossbr/rss-tuner/update-stations.yml?branch=master&style=flat-square&logo=githubactions&logoColor=white&label=Auto-Sync%20Links)](https://github.com/rodrigossbr/rss-tuner/actions/workflows/update-stations.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![Licença: MIT](https://img.shields.io/badge/Licen%C3%A7a-MIT-10B981?style=flat-square)](./LICENSE)

[🇺🇸 English](./README.md) • [🇧🇷 Português](./README.pt-br.md)

</div>

---

## ✨ Visão Geral

O **RSS Tuner** é um aplicativo open-source de rádio digital por streaming desenvolvido em **Flutter**, inspirado em **aparelhos automotivos e receivers Hi-Fi digitais** com **cores Neon personalizáveis**, **seletor de estado (RS / SC)** e uma arquitetura **100% Zero-Backend com atualização automática dos links** — pré-configurado com todas as **20 emissoras ao vivo** do **Grupo RBS (RS)** e da **NSC Comunicação (SC)**.

A partir de uma única base de código Flutter, roda em **Desktop (Windows, macOS, Linux), Android, Android Auto, iOS, Apple CarPlay e Web (GitHub Pages)** — sem nenhum servidor para manter e com custo zero de hospedagem.

> [!NOTE]
> **Aviso de Marcas:** **RSS Tuner** é um player open-source independente. Os nomes, frequências e transmissões das emissoras pertencem ao **Grupo RBS** e suas respectivas rádios; o aplicativo apenas sintoniza os streams públicos oficiais em HLS.

---

## 🚀 Principais Recursos

- **Interface de Rádio Digital Neon:**
  - Display LCD brilhante com frequência em destaque, indicadores estilo RDS (`STEREO`, `HLS LIVE`, `AUTO-SYNC`), sinal ao vivo e analisador **Neon Spectrum / VU Meter** animado com 12 barras.
  - **Régua de sintonia FM interativa (88–108 MHz)** com agulha luminosa animada.
  - **6 Presets de Cores Neon:** `RSS Cyber` (padrão Cobalt/Cyan/Emerald), `Synthwave`, `Amber Stereo`, `Laser Blue`, `Matrix Green` e `Crimson Drive`.
  - **Memórias Automotivas (`M1`–`M6`):** toque rápido para sintonizar, toque longo (segurar) para gravar a emissora atual no slot.
  - Layout responsivo que se adapta entre modo Cockpit (Desktop/Web) e compacto (Mobile), com filtros por rede e favoritos persistidos localmente.
- **Links Auto-Atualizáveis (Zero-Backend):**
  - Workflow diário no GitHub Actions (`07:00 UTC`) executa `tool/update_stations.dart`, testa cada manifesto HLS `.m3u8`, recupera automaticamente links quebrados via **Radio Browser API** e republica o `stations.json` no GitHub Pages.
  - Resiliência em tempo real: **Catálogo embarcado → Cache local → Feed ao vivo no GitHub Pages → Fallback `byuuid` na Radio Browser API** caso um stream caia.
- **Áudio Multiplataforma & Automotivo:**
  - **Desktop (Windows / Linux / macOS):** `media_kit` (`libmpv` completo com decodificação nativa HLS + MPEG-TS + AAC no Windows/Linux) e `just_audio` (AVPlayer no macOS).
  - **Android & Android Auto:** `audio_service` (`BaseAudioHandler` com árvore de navegação `getChildren`, `playFromMediaId` e comandos de volante `skipToNext`/`skipToPrevious`) + `automotive_app_desc.xml`.
  - **iOS & Apple CarPlay:** `CarPlaySceneDelegate.swift` nativo (`CPListTemplate` + `CPNowPlayingTemplate`) conectado ao Flutter via `MethodChannel` + áudio em background (`UIBackgroundModes: [audio]`).
  - **Web (GitHub Pages):** Reprodução HLS ao vivo direto no navegador via ponte JS-Interop com `hls.js` (`window.RssHlsBridge`) + metadados na MediaSession API.

---

## 🏗️ Arquitetura Zero-Backend & Auto-Recuperação

```mermaid
flowchart LR
    CRON["GitHub Actions Cron\n(Diário 07:00 UTC)\ntool/update_stations.dart"] -->|"Valida HLS .m3u8\n(HTTP 200 + #EXTM3U)"| CDN["CDNs HLS Oficiais RBS\n(rbsdirect / azioncdn)"]
    CRON -->|"Auto-cura links mortos"| RB["Radio Browser API\n(de1.api.radio-browser.info)"]
    CRON -->|"Commit automático & publica"| GHP["GitHub Pages\nstations.json"]

    GHP -->|"Sync em background\n(sem backend)"| APP["App RSS Tuner\n(Base Única Flutter)"]
    LOCAL["JSON Embarcado +\nCache SharedPreferences"] --> APP
    RB -.->|"Fallback em runtime\n(byuuid)"| APP

    APP --> WEB["Web\n(hls.js + MediaSession)"]
    APP --> DESK["Desktop\n(Windows / macOS / Linux\njust_audio_media_kit)"]
    APP --> AND["Android + Android Auto\n(audio_service MediaBrowser)"]
    APP --> IOS["iOS + Apple CarPlay\n(CarPlaySceneDelegate Swift)"]
```

---

## 📻 Catálogo Completo (20 Emissoras ao Vivo — RS & SC)

### Rio Grande do Sul — Grupo RBS (12 Emissoras)
| Rede | Emissora | Cidade / Região | Frequência | Formato |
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

### Santa Catarina — NSC Comunicação (8 Emissoras)
| Rede | Emissora | Cidade / Região | Frequência | Formato |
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

# Executar na Web (com reprodução HLS ao vivo via hls.js)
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

---

## 📄 Licença

Licenciado sob a [Licença MIT](./LICENSE) — Copyright © 2026 **Rodrigo S. Santos**.
