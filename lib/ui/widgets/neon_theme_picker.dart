import 'package:material_ui/material_ui.dart';

import '../../core/models/neon_theme_preset.dart';

class NeonThemePicker extends StatelessWidget {
  const NeonThemePicker({
    required this.activeTheme,
    required this.onSelectTheme,
    this.compact = false,
    super.key,
  });

  final NeonThemePreset activeTheme;
  final ValueChanged<NeonThemePreset> onSelectTheme;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 24.0 : 28.0;
    return Wrap(
      spacing: compact ? 6 : 8,
      runSpacing: compact ? 6 : 8,
      children: NeonThemePreset.presets.map((preset) {
        final selected = preset.id == activeTheme.id;
        return Tooltip(
          message: preset.name,
          child: Semantics(
            label: preset.name,
            button: true,
            selected: selected,
            child: InkWell(
              key: Key('neon_theme_${preset.id}'),
              borderRadius: BorderRadius.circular(999),
              onTap: () => onSelectTheme(preset),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: size,
                height: size,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? preset.primary.withValues(alpha: 0.22)
                      : Colors.white.withValues(alpha: 0.04),
                  border: Border.all(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.92)
                        : preset.primary.withValues(alpha: 0.45),
                    width: selected ? 1.8 : 1.1,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: preset.glow.withValues(alpha: selected ? 0.65 : 0.20),
                      blurRadius: selected ? 12 : 5,
                      spreadRadius: selected ? 0.5 : 0,
                    ),
                  ],
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[preset.primary, preset.secondary],
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: compact ? 11 : 13,
                          color: Colors.black,
                        )
                      : null,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
