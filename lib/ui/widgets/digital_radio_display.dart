import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_i18n.dart';
import '../../core/models/neon_theme_preset.dart';
import '../../core/models/tuner_state.dart';

class DigitalRadioDisplay extends StatefulWidget {
  const DigitalRadioDisplay({
    required this.theme,
    required this.snapshot,
    required this.catalogSource,
    required this.strings,
    this.compact = false,
    super.key,
  });

  final NeonThemePreset theme;
  final TunerSnapshot snapshot;
  final String catalogSource;
  final AppStrings strings;
  final bool compact;

  @override
  State<DigitalRadioDisplay> createState() => _DigitalRadioDisplayState();
}

class _DigitalRadioDisplayState extends State<DigitalRadioDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _meterController;

  @override
  void initState() {
    super.initState();
    _meterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant DigitalRadioDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snapshot.status != widget.snapshot.status) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.snapshot.isPlaying || widget.snapshot.isBuffering) {
      if (!_meterController.isAnimating) {
        _meterController.repeat();
      }
    } else {
      _meterController.stop();
    }
  }

  @override
  void dispose() {
    _meterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neon = widget.theme;
    final station = widget.snapshot.currentStation;
    final status = widget.snapshot.status;
    final s = widget.strings;

    final statusLabel = switch (status) {
      PlaybackStatus.playing => s.statusOnAir,
      PlaybackStatus.buffering => s.statusTuning,
      PlaybackStatus.paused => s.statusPaused,
      PlaybackStatus.error => s.statusError,
      PlaybackStatus.idle => s.statusStandby,
    };

    final statusColor = switch (status) {
      PlaybackStatus.playing => neon.secondary,
      PlaybackStatus.buffering => neon.primary,
      PlaybackStatus.error => const Color(0xFFEF4444),
      _ => Colors.white54,
    };

    final compact = widget.compact;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      padding: compact
          ? const EdgeInsets.fromLTRB(12, 8, 12, 6)
          : const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: BoxDecoration(
        color: neon.displayBg,
        borderRadius: BorderRadius.circular(compact ? 14 : 16),
        border: Border.all(
          color: neon.primary.withValues(alpha: 0.65),
          width: 1.6,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: neon.glow.withValues(alpha: 0.22),
            blurRadius: compact ? 18 : 28,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Top digital status LEDs
          Wrap(
            spacing: 6,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              _LedBadge(
                label: statusLabel,
                color: statusColor,
                glowing: status == PlaybackStatus.playing || status == PlaybackStatus.buffering,
              ),
              Wrap(
                spacing: 5,
                children: <Widget>[
                  _LedBadge(
                    label: station?.codec ?? 'AAC HLS',
                    color: neon.primary,
                    glowing: false,
                  ),
                  _LedBadge(
                    label: 'STEREO',
                    color: neon.secondary,
                    glowing: status == PlaybackStatus.playing,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: compact ? 6 : 8),

          // Main LCD Frequency + Station Readout
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: <Widget>[
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              station?.frequency ?? '--.-',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: compact ? 30 : 40,
                                fontWeight: FontWeight.w800,
                                height: 1.0,
                                letterSpacing: compact ? 1.2 : 1.6,
                                color: neon.primary,
                                shadows: <Shadow>[
                                  Shadow(
                                    color: neon.glow.withValues(alpha: 0.85),
                                    blurRadius: compact ? 12 : 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          station?.band ?? 'FM',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: compact ? 12 : 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: neon.secondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 2 : 4),
                    Text(
                      station?.name ?? s.selectStationPrompt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 15 : 17.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    if (!compact) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        station != null
                            ? '${station.city}/${station.state} • ${station.group} — ${station.tagline}'
                            : s.defaultDisplaySubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                      ),
                    ] else ...<Widget>[
                      Text(
                        station != null
                            ? '${station.city}/${station.state} • ${station.group}'
                            : s.defaultDisplaySubtitleCompact,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.white.withValues(alpha: 0.68),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Live Neon VU / Spectrum Analyzer
              SizedBox(
                width: compact ? 74 : 92,
                height: compact ? 34 : 46,
                child: AnimatedBuilder(
                  animation: _meterController,
                  builder: (context, _) {
                    return _NeonSpectrumBars(
                      phase: _meterController.value,
                      active: status == PlaybackStatus.playing,
                      buffering: status == PlaybackStatus.buffering,
                      primary: neon.primary,
                      secondary: neon.secondary,
                    );
                  },
                ),
              ),
            ],
          ),

          if (widget.snapshot.errorMessage != null) ...<Widget>[
            SizedBox(height: compact ? 4 : 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.55),
                ),
              ),
              child: Text(
                widget.snapshot.errorMessage!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10.5, color: Color(0xFFFCA5A5)),
              ),
            ),
          ],

          SizedBox(height: compact ? 6 : 8),
          // Digital FM Scale Ruler (88 — 108 MHz)
          _FmDialScale(
            frequencyMhz: station?.frequencyMhz ?? 93.7,
            primary: neon.primary,
            secondary: neon.secondary,
            compact: compact,
          ),
          if (!compact) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              widget.catalogSource,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                color: Colors.white.withValues(alpha: 0.48),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LedBadge extends StatelessWidget {
  const _LedBadge({
    required this.label,
    required this.color,
    required this.glowing,
  });

  final String label;
  final Color color;
  final bool glowing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
        boxShadow: glowing
            ? <BoxShadow>[
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _NeonSpectrumBars extends StatelessWidget {
  const _NeonSpectrumBars({
    required this.phase,
    required this.active,
    required this.buffering,
    required this.primary,
    required this.secondary,
  });

  final double phase;
  final bool active;
  final bool buffering;
  final Color primary;
  final Color secondary;

  @override
  Widget build(BuildContext context) {
    const barCount = 12;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List<Widget>.generate(barCount, (index) {
        final double level;
        if (active) {
          final wave1 = math.sin(phase * math.pi * 4 + index * 0.75);
          final wave2 = math.cos(phase * math.pi * 6 - index * 1.15);
          level = (0.35 + ((wave1 + wave2 + 2) / 4) * 0.65).clamp(0.16, 1.0);
        } else if (buffering) {
          final pulse = (math.sin(phase * math.pi * 2 - index * 0.55) + 1) / 2;
          level = 0.14 + pulse * 0.35;
        } else {
          level = 0.12;
        }

        final color = Color.lerp(primary, secondary, index / (barCount - 1)) ?? primary;

        return Container(
          width: 6,
          height: 64 * level,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: <Color>[primary, color, secondary],
            ),
            boxShadow: active
                ? <BoxShadow>[
                    BoxShadow(
                      color: color.withValues(alpha: 0.45),
                      blurRadius: 6,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}

class _FmDialScale extends StatelessWidget {
  const _FmDialScale({
    required this.frequencyMhz,
    required this.primary,
    required this.secondary,
    this.compact = false,
  });

  final double frequencyMhz;
  final Color primary;
  final Color secondary;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final normalized = ((frequencyMhz - 88.0) / (108.0 - 88.0)).clamp(0.0, 1.0);
    const marks = <String>['88', '92', '96', '100', '104', '108'];

    return Column(
      children: <Widget>[
        SizedBox(
          height: compact ? 13 : 18,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final needleX = (width - 4) * normalized;
              return Stack(
                alignment: Alignment.centerLeft,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List<Widget>.generate(41, (i) {
                      final isMajor = i % 8 == 0;
                      return Container(
                        width: isMajor ? 2 : 1,
                        height: isMajor ? 14 : 7,
                        color: Colors.white.withValues(alpha: isMajor ? 0.38 : 0.16),
                      );
                    }),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    left: needleX,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[secondary, primary],
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: primary.withValues(alpha: 0.9),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: marks
              .map(
                (label) => Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10.5,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
