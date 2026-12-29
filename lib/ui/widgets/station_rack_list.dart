import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_i18n.dart';
import '../../core/models/neon_theme_preset.dart';
import '../../core/models/radio_station.dart';

class StationRackList extends StatefulWidget {
  const StationRackList({
    required this.theme,
    required this.strings,
    required this.selectedState,
    required this.onSelectState,
    required this.favoritesOnly,
    required this.onToggleFavoritesOnly,
    required this.stations,
    required this.currentStationId,
    required this.isPlaying,
    required this.isFavorite,
    required this.onSelectStation,
    required this.onToggleFavorite,
    this.scrollable = true,
    super.key,
  });

  final NeonThemePreset theme;
  final AppStrings strings;
  final String selectedState;
  final ValueChanged<String> onSelectState;
  final bool favoritesOnly;
  final VoidCallback onToggleFavoritesOnly;
  final List<RadioStation> stations;
  final String? currentStationId;
  final bool isPlaying;
  final bool Function(String stationId) isFavorite;
  final ValueChanged<RadioStation> onSelectStation;
  final ValueChanged<String> onToggleFavorite;
  final bool scrollable;

  @override
  State<StationRackList> createState() => _StationRackListState();
}

class _StationRackListState extends State<StationRackList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final stations = widget.stations;
    final s = widget.strings;

    final Widget listBody;
    if (stations.isEmpty) {
      listBody = Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 28),
          child: Text(
            s.emptyFilterMessage,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
          ),
        ),
      );
    } else {
      final listView = ListView.separated(
        controller: widget.scrollable ? _scrollController : null,
        shrinkWrap: !widget.scrollable,
        physics: widget.scrollable
            ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
            : const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(right: widget.scrollable ? 14 : 0, bottom: 2),
        itemCount: stations.length,
        separatorBuilder: (_, _) => const SizedBox(height: 6),
        itemBuilder: (context, index) {
          final station = stations[index];
          final active = station.id == widget.currentStationId;
          final fav = widget.isFavorite(station.id);

          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => widget.onSelectStation(station),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: active
                      ? theme.primary.withValues(alpha: 0.18)
                      : Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active
                        ? theme.primary
                        : Colors.white.withValues(alpha: 0.08),
                    width: active ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 58,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.displayBg,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: active
                              ? theme.secondary
                              : theme.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          Text(
                            station.frequency,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: active ? theme.secondary : theme.primary,
                            ),
                          ),
                          Text(
                            station.band,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 9,
                              color: Colors.white.withValues(alpha: 0.60),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  station.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              if (active && widget.isPlaying) ...<Widget>[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.graphic_eq_rounded,
                                  size: 15,
                                  color: theme.secondary,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 1),
                          Text(
                            '${station.city}/${station.state} • ${station.group}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: theme.primary.withValues(alpha: 0.90),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (station.tagline.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 1),
                            Text(
                              station.tagline,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.56),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: fav ? s.removeFavTooltip : s.favoriteStationTooltip,
                      onPressed: () => widget.onToggleFavorite(station.id),
                      icon: Icon(
                        fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: fav ? theme.secondary : Colors.white54,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

      listBody = widget.scrollable
          ? ScrollbarTheme(
              data: ScrollbarThemeData(
                thickness: const WidgetStatePropertyAll<double>(5),
                radius: const Radius.circular(8),
                crossAxisMargin: 1,
                thumbColor: WidgetStatePropertyAll<Color>(
                  theme.primary.withValues(alpha: 0.45),
                ),
              ),
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                child: listView,
              ),
            )
          : listView;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Text(
                  '${s.stationsHeading} (${stations.length})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: theme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Tooltip(
                    message: widget.favoritesOnly
                        ? s.favoritesOnlyOnTooltip
                        : s.favoritesOnlyOffTooltip,
                    child: InkWell(
                      key: const Key('favorites_only_toggle'),
                      borderRadius: BorderRadius.circular(9),
                      onTap: widget.onToggleFavoritesOnly,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: widget.favoritesOnly
                              ? theme.secondary.withValues(alpha: 0.26)
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: widget.favoritesOnly
                                ? theme.secondary
                                : Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Icon(
                          widget.favoritesOnly
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 14,
                          color: widget.favoritesOnly ? theme.secondary : Colors.white70,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _StateSelectorPills(
                    theme: theme,
                    allLabel: s.stateAllLabel,
                    selectedState: widget.selectedState,
                    onSelectState: widget.onSelectState,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (widget.scrollable)
            Expanded(child: listBody)
          else
            listBody,
        ],
      ),
    );
  }
}

class _StateSelectorPills extends StatelessWidget {
  const _StateSelectorPills({
    required this.theme,
    required this.allLabel,
    required this.selectedState,
    required this.onSelectState,
  });

  final NeonThemePreset theme;
  final String allLabel;
  final String selectedState;
  final ValueChanged<String> onSelectState;

  @override
  Widget build(BuildContext context) {
    final items = <(String, String)>[
      ('ALL', allLabel),
      ('RS', 'RS'),
      ('SC', 'SC'),
      ('PR', 'PR'),
    ];

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items.map((entry) {
          final code = entry.$1;
          final label = entry.$2;
          final active = selectedState == code;
          return InkWell(
            key: Key('state_filter_$code'),
            borderRadius: BorderRadius.circular(8),
            onTap: () => onSelectState(code),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: active ? theme.primary.withValues(alpha: 0.28) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: active
                    ? Border.all(color: theme.primary.withValues(alpha: 0.85))
                    : null,
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: active ? Colors.white : Colors.white60,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
