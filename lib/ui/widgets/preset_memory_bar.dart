import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_i18n.dart';
import '../../core/models/neon_theme_preset.dart';
import '../../core/models/radio_station.dart';

class PresetMemoryBar extends StatelessWidget {
  const PresetMemoryBar({
    required this.theme,
    required this.strings,
    required this.currentStationId,
    required this.stationForSlot,
    required this.onTapSlot,
    required this.onLongPressSlot,
    this.compact = false,
    super.key,
  });

  final NeonThemePreset theme;
  final AppStrings strings;
  final String? currentStationId;
  final RadioStation? Function(int slot) stationForSlot;
  final ValueChanged<int> onTapSlot;
  final ValueChanged<int> onLongPressSlot;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Row(
        children: List<Widget>.generate(6, (index) {
          final slot = index + 1;
          final station = stationForSlot(slot);
          final isActive = station != null && station.id == currentStationId;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index < 5 ? 5 : 0),
              child: Tooltip(
                message: station != null
                    ? 'M$slot: ${station.name} (${station.frequency}) — ${strings.presetTooltipOverwrite}'
                    : 'M$slot ${strings.presetTooltipEmpty}',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => onTapSlot(slot),
                    onLongPress: () => onLongPressSlot(slot),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
                      decoration: BoxDecoration(
                        color: isActive
                            ? theme.primary.withValues(alpha: 0.24)
                            : Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: isActive
                              ? theme.primary
                              : Colors.white.withValues(alpha: 0.14),
                          width: isActive ? 1.4 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'M$slot',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: isActive ? theme.secondary : theme.primary,
                            ),
                          ),
                          Text(
                            station?.frequency ?? '--.-',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.90),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 4,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              strings.presetsHeading,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: theme.secondary,
              ),
            ),
            Text(
              strings.presetsHint,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.50),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Column(
          children: <Widget>[
            Row(
              children: List<Widget>.generate(3, (i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 6 : 0),
                    child: _buildDesktopSlot(i + 1),
                  ),
                );
              }),
            ),
            const SizedBox(height: 6),
            Row(
              children: List<Widget>.generate(3, (i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 6 : 0),
                    child: _buildDesktopSlot(i + 4),
                  ),
                );
              }),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopSlot(int slot) {
    final station = stationForSlot(slot);
    final isActive = station != null && station.id == currentStationId;

    return Tooltip(
      message: station != null
          ? 'M$slot: ${station.name} (${station.frequency} ${station.band}) — ${strings.presetTooltipOverwrite}'
          : 'M$slot ${strings.presetTooltipEmpty}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onTapSlot(slot),
          onLongPress: () => onLongPressSlot(slot),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: isActive
                  ? theme.primary.withValues(alpha: 0.22)
                  : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isActive
                    ? theme.primary
                    : Colors.white.withValues(alpha: 0.14),
                width: isActive ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'M$slot',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: isActive ? theme.secondary : theme.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        station?.frequency ?? '--.-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.90),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  station?.shortName ?? strings.presetEmptyLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
