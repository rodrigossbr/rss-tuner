import 'package:material_ui/material_ui.dart';

import '../../core/controllers/tuner_controller.dart';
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

        return Scaffold(
          backgroundColor: neon.chassis,
          body: SafeArea(
            child: Column(
              children: <Widget>[
                _TopHeaderBar(
                  theme: neon,
                  syncing: controller.syncingCatalog,
                  onSync: () async {
                    final updated = await controller.syncRemoteCatalog();
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          updated
                              ? 'Catálogo de streams sincronizado com sucesso!'
                              : 'Usando catálogo local verificado (sem alterações remotas).',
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
                            final headUnit = _HeadUnitColumn(
                              controller: controller,
                              neon: neon,
                            );
                            final rack = StationRackList(
                              theme: neon,
                              selectedState: controller.selectedState,
                              onSelectState: controller.setStateFilter,
                              filters: controller.availableFilters,
                              selectedFilter: controller.selectedFilter,
                              stations: controller.filteredStations,
                              currentStationId: snap.currentStation?.id,
                              isPlaying: snap.isPlaying,
                              isFavorite: controller.isFavorite,
                              onSelectFilter: controller.setFilter,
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
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight: constraints.maxHeight * 0.56,
                                    ),
                                    child: headUnit,
                                  ),
                                  const SizedBox(height: 10),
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
    required this.syncing,
    required this.onSync,
  });

  final NeonThemePreset theme;
  final bool syncing;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                width: 30,
                height: 30,
                errorBuilder: (_, _, _) => Icon(
                  Icons.radio_rounded,
                  color: theme.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'RSS Tuner',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Digital Neon FM • Grupo RBS (RS) & NSC (SC) • Android Auto & CarPlay',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.62),
                      ),
                    ),
                  ],
                ),
              ),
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
                  syncing ? 'Sincronizando...' : 'Sincronizar Links',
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
  });

  final TunerController controller;
  final NeonThemePreset neon;

  @override
  Widget build(BuildContext context) {
    final snap = controller.snapshot;
    final current = snap.currentStation;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: neon.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  DigitalRadioDisplay(
                    theme: neon,
                    snapshot: snap,
                    catalogSource: controller.catalogSource,
                  ),
                  const SizedBox(height: 8),

                  // Main Car-Stereo Transport Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      _TransportButton(
                        tooltip: 'Estação anterior',
                        icon: Icons.skip_previous_rounded,
                        theme: neon,
                        onPressed: controller.previousStation,
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: controller.togglePlayPause,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: <Color>[neon.primary, neon.secondary],
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: neon.glow.withValues(alpha: 0.45),
                                blurRadius: 16,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Icon(
                            snap.isBuffering
                                ? Icons.hourglass_top_rounded
                                : (snap.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                            size: 26,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _TransportButton(
                        tooltip: 'Parar',
                        icon: Icons.stop_rounded,
                        theme: neon,
                        onPressed: controller.stop,
                      ),
                      const SizedBox(width: 12),
                      _TransportButton(
                        tooltip: 'Próxima estação',
                        icon: Icons.skip_next_rounded,
                        theme: neon,
                        onPressed: controller.nextStation,
                      ),
                      if (current != null) ...<Widget>[
                        const SizedBox(width: 12),
                        _TransportButton(
                          tooltip: controller.isFavorite(current.id)
                              ? 'Remover dos favoritos'
                              : 'Salvar nos favoritos',
                          icon: controller.isFavorite(current.id)
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          theme: neon,
                          highlighted: controller.isFavorite(current.id),
                          onPressed: () => controller.toggleFavorite(current.id),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Volume Slider
                  SizedBox(
                    height: 30,
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: snap.muted ? 'Ativar som' : 'Silenciar',
                          onPressed: controller.toggleMute,
                          icon: Icon(
                            snap.muted || snap.volume == 0
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            size: 20,
                            color: neon.primary,
                          ),
                        ),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 3,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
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
                          width: 38,
                          child: Text(
                            '${((snap.muted ? 0.0 : snap.volume) * 100).round()}%',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),

                  // 6-Slot Car Stereo Presets
                  PresetMemoryBar(
                    theme: neon,
                    currentStationId: current?.id,
                    stationForSlot: controller.stationForPreset,
                    onTapSlot: controller.tunePreset,
                    onLongPressSlot: (slot) async {
                      await controller.saveCurrentToPreset(slot);
                      if (!context.mounted || current == null) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${current.shortName} salva na memória M$slot!'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),

                  // Neon Color Theme Selector (compact inline LED swatches)
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        'ILUMINAÇÃO NEON',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: neon.primary,
                        ),
                      ),
                      NeonThemePicker(
                        activeTheme: neon,
                        onSelectTheme: controller.setTheme,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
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
  });

  final String tooltip;
  final IconData icon;
  final NeonThemePreset theme;
  final VoidCallback onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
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
          onPressed: onPressed,
          icon: Icon(
            icon,
            size: 20,
            color: highlighted ? theme.secondary : Colors.white,
          ),
        ),
      ),
    );
  }
}
