import 'package:material_ui/material_ui.dart';

import '../../core/controllers/tuner_controller.dart';
import '../../core/i18n/app_i18n.dart';
import '../../core/models/neon_theme_preset.dart';
import '../widgets/digital_radio_display.dart';
import '../widgets/neon_theme_picker.dart';
import '../widgets/preset_memory_bar.dart';
import '../widgets/station_rack_list.dart';

class TunerHomePage extends StatelessWidget {
  const TunerHomePage({
    required this.controller,
    super.key,
  });

  final TunerController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final neon = controller.theme;
        final snap = controller.snapshot;
        final s = controller.strings;

        return Scaffold(
          backgroundColor: neon.chassis,
          body: SafeArea(
            child: Column(
              children: <Widget>[
                _TopHeaderBar(
                  theme: neon,
                  lang: controller.lang,
                  strings: s,
                  syncing: controller.syncingCatalog,
                  onToggleLang: controller.toggleLang,
                  onSync: () async {
                    final updated = await controller.syncRemoteCatalog();
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          updated ? s.syncSuccessSnack : s.syncLocalSnack,
                        ),
                      ),
                    );
                  },
                ),
                Expanded(
                  child: !controller.ready
                      ? Center(
                          child: CircularProgressIndicator(color: neon.primary),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 820;
                            final isCompactHeadUnit = !isWide || constraints.maxHeight < 525;
                            final headUnit = _HeadUnitColumn(
                              controller: controller,
                              neon: neon,
                              compact: isCompactHeadUnit,
                            );
                            final rack = StationRackList(
                              theme: neon,
                              strings: s,
                              selectedState: controller.selectedState,
                              onSelectState: controller.setStateFilter,
                              favoritesOnly: controller.favoritesOnly,
                              onToggleFavoritesOnly: controller.toggleFavoritesOnly,
                              stations: controller.filteredStations,
                              currentStationId: snap.currentStation?.id,
                              isPlaying: snap.isPlaying,
                              isFavorite: controller.isFavorite,
                              onSelectStation: (station) =>
                                  controller.tuneStation(station, autoPlay: true),
                              onToggleFavorite: controller.toggleFavorite,
                            );

                            if (isWide) {
                              return Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 1020,
                                    maxHeight: 540,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        Expanded(flex: 6, child: headUnit),
                                        const SizedBox(width: 14),
                                        Expanded(flex: 5, child: rack),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }

                            return Padding(
                              padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  headUnit,
                                  const SizedBox(height: 8),
                                  Expanded(child: rack),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TopHeaderBar extends StatelessWidget {
  const _TopHeaderBar({
    required this.theme,
    required this.lang,
    required this.strings,
    required this.syncing,
    required this.onToggleLang,
    required this.onSync,
  });

  final NeonThemePreset theme;
  final AppLang lang;
  final AppStrings strings;
  final bool syncing;
  final VoidCallback onToggleLang;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 520;
    final isPt = lang == AppLang.pt;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: narrow ? 12 : 16,
        vertical: narrow ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: theme.surface.withValues(alpha: 0.92),
        border: Border(
          bottom: BorderSide(color: theme.primary.withValues(alpha: 0.25)),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: Row(
            children: <Widget>[
              Image.asset(
                'assets/images/logo-icon.png',
                width: narrow ? 26 : 30,
                height: narrow ? 26 : 30,
                errorBuilder: (_, _, _) => Icon(
                  Icons.radio_rounded,
                  color: theme.primary,
                  size: narrow ? 22 : 26,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'RSS Tuner',
                      style: TextStyle(
                        fontSize: narrow ? 14.5 : 15.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      strings.headerSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: narrow ? 10 : 11,
                        color: Colors.white.withValues(alpha: 0.62),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: strings.switchLangTooltip,
                child: InkWell(
                  key: const Key('lang_toggle'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: onToggleLang,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: narrow ? 7 : 9,
                      vertical: narrow ? 4 : 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.primary.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'PT',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: narrow ? 10 : 11,
                            fontWeight: FontWeight.w800,
                            color: isPt ? theme.primary : Colors.white54,
                          ),
                        ),
                        Text(
                          ' | ',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: narrow ? 10 : 11,
                            color: Colors.white24,
                          ),
                        ),
                        Text(
                          'EN',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: narrow ? 10 : 11,
                            fontWeight: FontWeight.w800,
                            color: !isPt ? theme.primary : Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              if (narrow)
                IconButton(
                  tooltip: syncing ? strings.syncingLinks : strings.syncLinks,
                  visualDensity: VisualDensity.compact,
                  onPressed: syncing ? null : onSync,
                  icon: syncing
                      ? SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.secondary,
                          ),
                        )
                      : Icon(Icons.sync_rounded, size: 18, color: theme.secondary),
                )
              else
                OutlinedButton.icon(
                  onPressed: syncing ? null : onSync,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.secondary,
                    side: BorderSide(color: theme.secondary.withValues(alpha: 0.55)),
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: syncing
                      ? SizedBox(
                          width: 13,
                          height: 13,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.secondary,
                          ),
                        )
                      : const Icon(Icons.sync_rounded, size: 15),
                  label: Text(
                    syncing ? strings.syncingLinks : strings.syncLinks,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeadUnitColumn extends StatelessWidget {
  const _HeadUnitColumn({
    required this.controller,
    required this.neon,
    this.compact = false,
  });

  final TunerController controller;
  final NeonThemePreset neon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final snap = controller.snapshot;
    final current = snap.currentStation;
    final s = controller.strings;

    return Container(
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: neon.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(compact ? 18 : 20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DigitalRadioDisplay(
            theme: neon,
            snapshot: snap,
            catalogSource: controller.catalogSource,
            strings: s,
            compact: compact,
          ),
          SizedBox(height: compact ? 6 : 8),

          // Main Car-Stereo Transport Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _TransportButton(
                tooltip: s.prevStationTooltip,
                icon: Icons.skip_previous_rounded,
                theme: neon,
                compact: compact,
                onPressed: controller.previousStation,
              ),
              SizedBox(width: compact ? 8 : 12),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: controller.togglePlayPause,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: compact ? 42 : 48,
                  height: compact ? 42 : 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: <Color>[neon.primary, neon.secondary],
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: neon.glow.withValues(alpha: 0.45),
                        blurRadius: compact ? 12 : 16,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    snap.isBuffering
                        ? Icons.hourglass_top_rounded
                        : (snap.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    size: compact ? 22 : 26,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(width: compact ? 8 : 12),
              _TransportButton(
                tooltip: s.stopTooltip,
                icon: Icons.stop_rounded,
                theme: neon,
                compact: compact,
                onPressed: controller.stop,
              ),
              SizedBox(width: compact ? 8 : 12),
              _TransportButton(
                tooltip: s.nextStationTooltip,
                icon: Icons.skip_next_rounded,
                theme: neon,
                compact: compact,
                onPressed: controller.nextStation,
              ),
              if (current != null) ...<Widget>[
                SizedBox(width: compact ? 8 : 12),
                _TransportButton(
                  tooltip: controller.isFavorite(current.id)
                      ? s.removeFavTooltip
                      : s.addFavTooltip,
                  icon: controller.isFavorite(current.id)
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  theme: neon,
                  compact: compact,
                  highlighted: controller.isFavorite(current.id),
                  onPressed: () => controller.toggleFavorite(current.id),
                ),
              ],
            ],
          ),
          SizedBox(height: compact ? 4 : 6),

          // Volume Slider
          SizedBox(
            height: compact ? 24 : 30,
            child: Row(
              children: <Widget>[
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints.tightFor(
                    width: compact ? 28 : 34,
                    height: compact ? 24 : 30,
                  ),
                  tooltip: snap.muted ? s.unmuteTooltip : s.muteTooltip,
                  onPressed: controller.toggleMute,
                  icon: Icon(
                    snap.muted || snap.volume == 0
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    size: compact ? 18 : 20,
                    color: neon.primary,
                  ),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: RoundSliderThumbShape(
                        enabledThumbRadius: compact ? 6 : 7,
                      ),
                      overlayShape: RoundSliderOverlayShape(
                        overlayRadius: compact ? 11 : 14,
                      ),
                      activeTrackColor: neon.primary,
                      inactiveTrackColor: Colors.white.withValues(alpha: 0.14),
                      thumbColor: neon.secondary,
                      overlayColor: neon.glow.withValues(alpha: 0.25),
                    ),
                    child: Slider(
                      value: snap.muted ? 0.0 : snap.volume,
                      onChanged: controller.setVolume,
                    ),
                  ),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    '${((snap.muted ? 0.0 : snap.volume) * 100).round()}%',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: compact ? 10.5 : 11.5,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? 6 : 6),

          // 6-Slot Car Stereo Presets
          PresetMemoryBar(
            theme: neon,
            strings: s,
            currentStationId: current?.id,
            stationForSlot: controller.stationForPreset,
            compact: compact,
            onTapSlot: controller.tunePreset,
            onLongPressSlot: (slot) async {
              await controller.saveCurrentToPreset(slot);
              if (!context.mounted || current == null) {
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${current.shortName} ${s.presetSavedSnackSuffix} M$slot!'),
                ),
              );
            },
          ),
          SizedBox(height: compact ? 6 : 8),

          // Neon Color Theme Selector (compact inline LED swatches)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                compact ? s.neonLabelCompact : s.neonLabel,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: compact ? 10 : 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: neon.primary,
                ),
              ),
              NeonThemePicker(
                activeTheme: neon,
                compact: compact,
                onSelectTheme: controller.setTheme,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TransportButton extends StatelessWidget {
  const _TransportButton({
    required this.tooltip,
    required this.icon,
    required this.theme,
    required this.onPressed,
    this.highlighted = false,
    this.compact = false,
  });

  final String tooltip;
  final IconData icon;
  final NeonThemePreset theme;
  final VoidCallback onPressed;
  final bool highlighted;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final dim = compact ? 34.0 : 38.0;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: highlighted
            ? theme.secondary.withValues(alpha: 0.20)
            : Colors.white.withValues(alpha: 0.06),
        shape: CircleBorder(
          side: BorderSide(
            color: highlighted
                ? theme.secondary
                : Colors.white.withValues(alpha: 0.16),
          ),
        ),
        child: IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tightFor(width: dim, height: dim),
          onPressed: onPressed,
          icon: Icon(
            icon,
            size: compact ? 18 : 20,
            color: highlighted ? theme.secondary : Colors.white,
          ),
        ),
      ),
    );
  }
}
