import 'package:flutter/foundation.dart';

import 'url_lang_sync_stub.dart'
    if (dart.library.js_interop) 'url_lang_sync_web.dart' as url_sync;

enum AppLang {
  pt('pt'),
  en('en');

  const AppLang(this.code);
  final String code;

  static AppLang? parse(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final normalized = raw.trim().toLowerCase();
    if (normalized == 'pt' || normalized.startsWith('pt-') || normalized.startsWith('pt_')) {
      return AppLang.pt;
    }
    if (normalized == 'en' || normalized.startsWith('en-') || normalized.startsWith('en_')) {
      return AppLang.en;
    }
    return null;
  }

  /// Reads `?lang=en` or `?lang=pt` from `Uri.base` on Web so README links
  /// always open in the matching language.
  static AppLang? detectFromUrl([Uri? uri]) {
    if (uri == null && !kIsWeb) {
      return null;
    }
    final target = uri ?? Uri.base;
    return parse(target.queryParameters['lang']);
  }

  static void syncUrlParam(AppLang lang) {
    url_sync.syncBrowserUrlLang(lang.code);
  }
}

class AppStrings {
  const AppStrings({
    required this.appTitle,
    required this.headerSubtitle,
    required this.syncingLinks,
    required this.syncLinks,
    required this.syncSuccessSnack,
    required this.syncLocalSnack,
    required this.switchLangTooltip,
    required this.statusOnAir,
    required this.statusTuning,
    required this.statusPaused,
    required this.statusError,
    required this.statusStandby,
    required this.selectStationPrompt,
    required this.defaultDisplaySubtitle,
    required this.defaultDisplaySubtitleCompact,
    required this.catalogSourceLocal,
    required this.catalogSourceSynced,
    required this.prevStationTooltip,
    required this.stopTooltip,
    required this.nextStationTooltip,
    required this.removeFavTooltip,
    required this.addFavTooltip,
    required this.unmuteTooltip,
    required this.muteTooltip,
    required this.neonLabel,
    required this.neonLabelCompact,
    required this.presetsHeading,
    required this.presetsHint,
    required this.presetEmptyLabel,
    required this.presetSavedSnackSuffix,
    required this.presetTooltipOverwrite,
    required this.presetTooltipEmpty,
    required this.stationsHeading,
    required this.stateAllLabel,
    required this.favoritesOnlyOnTooltip,
    required this.favoritesOnlyOffTooltip,
    required this.emptyFilterMessage,
    required this.favoriteStationTooltip,
    required this.streamUnavailablePrefix,
    required this.streamUnavailableSuffix,
  });

  final String appTitle;
  final String headerSubtitle;
  final String syncingLinks;
  final String syncLinks;
  final String syncSuccessSnack;
  final String syncLocalSnack;
  final String switchLangTooltip;
  final String statusOnAir;
  final String statusTuning;
  final String statusPaused;
  final String statusError;
  final String statusStandby;
  final String selectStationPrompt;
  final String defaultDisplaySubtitle;
  final String defaultDisplaySubtitleCompact;
  final String catalogSourceLocal;
  final String catalogSourceSynced;
  final String prevStationTooltip;
  final String stopTooltip;
  final String nextStationTooltip;
  final String removeFavTooltip;
  final String addFavTooltip;
  final String unmuteTooltip;
  final String muteTooltip;
  final String neonLabel;
  final String neonLabelCompact;
  final String presetsHeading;
  final String presetsHint;
  final String presetEmptyLabel;
  final String presetSavedSnackSuffix;
  final String presetTooltipOverwrite;
  final String presetTooltipEmpty;
  final String stationsHeading;
  final String stateAllLabel;
  final String favoritesOnlyOnTooltip;
  final String favoritesOnlyOffTooltip;
  final String emptyFilterMessage;
  final String favoriteStationTooltip;
  final String streamUnavailablePrefix;
  final String streamUnavailableSuffix;

  static AppStrings of(AppLang lang) => lang == AppLang.en ? en : pt;

  static const AppStrings pt = AppStrings(
    appTitle: 'RSS Tuner — Rádio Digital Neon',
    headerSubtitle: 'Digital Neon FM • Região Sul (RS • SC • PR) • Android Auto & CarPlay',
    syncingLinks: 'Sincronizando...',
    syncLinks: 'Sincronizar Links',
    syncSuccessSnack: 'Catálogo de streams sincronizado com sucesso!',
    syncLocalSnack: 'Usando catálogo local verificado (sem alterações remotas).',
    switchLangTooltip: 'Switch to English',
    statusOnAir: 'ON AIR • LIVE',
    statusTuning: 'SINTONIZANDO...',
    statusPaused: 'PAUSADO',
    statusError: 'SINAL INDISPONÍVEL',
    statusStandby: 'STANDBY',
    selectStationPrompt: 'Selecione uma rádio',
    defaultDisplaySubtitle: 'Região Sul (RS • SC • PR) • Streaming ao vivo',
    defaultDisplaySubtitleCompact: 'Região Sul (RS • SC • PR)',
    catalogSourceLocal: 'Base Embarcada • Cache Local',
    catalogSourceSynced: 'Sincronizado (Auto-Update)',
    prevStationTooltip: 'Estação anterior',
    stopTooltip: 'Parar',
    nextStationTooltip: 'Próxima estação',
    removeFavTooltip: 'Remover dos favoritos',
    addFavTooltip: 'Salvar nos favoritos',
    unmuteTooltip: 'Ativar som',
    muteTooltip: 'Silenciar',
    neonLabel: 'ILUMINAÇÃO NEON',
    neonLabelCompact: 'NEON',
    presetsHeading: 'MEMÓRIAS RÁPIDAS (M1–M6)',
    presetsHint: 'Segure para salvar a estação atual',
    presetEmptyLabel: 'Vazio',
    presetSavedSnackSuffix: 'salva na memória',
    presetTooltipOverwrite: 'Segure para sobrescrever',
    presetTooltipEmpty: 'vazio — Segure para salvar estação atual',
    stationsHeading: 'ESTAÇÕES',
    stateAllLabel: 'Sul',
    favoritesOnlyOnTooltip: 'Mostrando apenas favoritas (clique para ver todas)',
    favoritesOnlyOffTooltip: 'Mostrar apenas favoritas',
    emptyFilterMessage: 'Nenhuma emissora neste filtro.',
    favoriteStationTooltip: 'Favoritar estação',
    streamUnavailablePrefix: 'Sinal indisponível em',
    streamUnavailableSuffix: 'Tente Sincronizar Links.',
  );

  static const AppStrings en = AppStrings(
    appTitle: 'RSS Tuner — Digital Neon Radio',
    headerSubtitle: 'Digital Neon FM • Southern Brazil (RS • SC • PR) • Android Auto & CarPlay',
    syncingLinks: 'Syncing...',
    syncLinks: 'Sync Links',
    syncSuccessSnack: 'Stream catalog synced successfully!',
    syncLocalSnack: 'Using verified local catalog (no remote changes).',
    switchLangTooltip: 'Mudar para Português (PT-BR)',
    statusOnAir: 'ON AIR • LIVE',
    statusTuning: 'TUNING...',
    statusPaused: 'PAUSED',
    statusError: 'SIGNAL UNAVAILABLE',
    statusStandby: 'STANDBY',
    selectStationPrompt: 'Select a radio station',
    defaultDisplaySubtitle: 'Southern Brazil (RS • SC • PR) • Live Streaming',
    defaultDisplaySubtitleCompact: 'Southern Brazil (RS • SC • PR)',
    catalogSourceLocal: 'Bundled Base • Local Cache',
    catalogSourceSynced: 'Synced (Auto-Update)',
    prevStationTooltip: 'Previous station',
    stopTooltip: 'Stop',
    nextStationTooltip: 'Next station',
    removeFavTooltip: 'Remove from favorites',
    addFavTooltip: 'Save to favorites',
    unmuteTooltip: 'Unmute',
    muteTooltip: 'Mute',
    neonLabel: 'NEON LIGHTING',
    neonLabelCompact: 'NEON',
    presetsHeading: 'QUICK PRESETS (M1–M6)',
    presetsHint: 'Hold to save current station',
    presetEmptyLabel: 'Empty',
    presetSavedSnackSuffix: 'saved to slot',
    presetTooltipOverwrite: 'Hold to overwrite',
    presetTooltipEmpty: 'empty — Hold to save current station',
    stationsHeading: 'STATIONS',
    stateAllLabel: 'South',
    favoritesOnlyOnTooltip: 'Showing favorites only (click to show all)',
    favoritesOnlyOffTooltip: 'Show favorites only',
    emptyFilterMessage: 'No stations match this filter.',
    favoriteStationTooltip: 'Favorite station',
    streamUnavailablePrefix: 'Signal unavailable for',
    streamUnavailableSuffix: 'Try Sync Links.',
  );
}
