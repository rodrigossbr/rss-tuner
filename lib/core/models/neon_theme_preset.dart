import 'package:material_ui/material_ui.dart';

class NeonThemePreset {
  const NeonThemePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.primary,
    required this.secondary,
    required this.glow,
    required this.surface,
    required this.chassis,
    required this.displayBg,
  });

  final String id;
  final String name;
  final String subtitle;
  final Color primary;
  final Color secondary;
  final Color glow;
  final Color surface;
  final Color chassis;
  final Color displayBg;

  static const List<NeonThemePreset> presets = <NeonThemePreset>[
    NeonThemePreset(
      id: 'rss-cyber',
      name: 'RSS Cyber',
      subtitle: 'Cyan & Emerald',
      primary: Color(0xFF0EA5E9),
      secondary: Color(0xFF10B981),
      glow: Color(0xFF38BDF8),
      surface: Color(0xFF0F172A),
      chassis: Color(0xFF070B14),
      displayBg: Color(0xFF03111E),
    ),
    NeonThemePreset(
      id: 'synthwave',
      name: 'Synthwave',
      subtitle: 'Magenta & Violet',
      primary: Color(0xFFF43F5E),
      secondary: Color(0xFFA855F7),
      glow: Color(0xFFFB7185),
      surface: Color(0xFF1A0F24),
      chassis: Color(0xFF0B0612),
      displayBg: Color(0xFF14061B),
    ),
    NeonThemePreset(
      id: 'amber-stereo',
      name: 'Amber Car',
      subtitle: 'Clássico Painel Âmbar',
      primary: Color(0xFFF59E0B),
      secondary: Color(0xFFFDE047),
      glow: Color(0xFFFBBF24),
      surface: Color(0xFF1C160B),
      chassis: Color(0xFF0D0A05),
      displayBg: Color(0xFF171004),
    ),
    NeonThemePreset(
      id: 'laser-blue',
      name: 'Laser Blue',
      subtitle: 'Cobalt & Ice',
      primary: Color(0xFF3B82F6),
      secondary: Color(0xFF67E8F9),
      glow: Color(0xFF60A5FA),
      surface: Color(0xFF0D162B),
      chassis: Color(0xFF050A17),
      displayBg: Color(0xFF040F24),
    ),
    NeonThemePreset(
      id: 'matrix-green',
      name: 'Phosphor',
      subtitle: 'Verde Neon Digital',
      primary: Color(0xFF22C55E),
      secondary: Color(0xFFA3E635),
      glow: Color(0xFF4ADE80),
      surface: Color(0xFF0A1B11),
      chassis: Color(0xFF040C07),
      displayBg: Color(0xFF03150A),
    ),
    NeonThemePreset(
      id: 'crimson-drive',
      name: 'Crimson GT',
      subtitle: 'Sport Red & Orange',
      primary: Color(0xFFEF4444),
      secondary: Color(0xFFFB923C),
      glow: Color(0xFFF87171),
      surface: Color(0xFF1F0E10),
      chassis: Color(0xFF0E0506),
      displayBg: Color(0xFF1A0608),
    ),
  ];

  static NeonThemePreset byId(String id) {
    return presets.firstWhere(
      (preset) => preset.id == id,
      orElse: () => presets.first,
    );
  }
}
