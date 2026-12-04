import 'package:flutter/material.dart';

enum AppVisualTheme {
  ivoryEditorial(
    id: 'ivory_editorial',
    label: 'Ivory Editorial',
    description: 'Warm ivory stationery, crisp ink, and tactile paper grain',
  ),
  graphitePress(
    id: 'graphite_press',
    label: 'Graphite Press',
    description:
        'Deep letterpress graphite, carbon slate, and structured depth',
  ),
  softClay(
    id: 'soft_clay',
    label: 'Soft Clay',
    description: 'Sun-warmed stone, sculpted clay surfaces, and tactile depth',
  );

  const AppVisualTheme({
    required this.id,
    required this.label,
    required this.description,
  });

  final String id;
  final String label;
  final String description;

  static AppVisualTheme fromId(String? value) {
    switch (value) {
      case 'ivory_editorial':
      case 'minimalist':
        return AppVisualTheme.ivoryEditorial;
      case 'graphite_press':
      case 'aurora':
        return AppVisualTheme.graphitePress;
      case 'soft_clay':
      case 'chunky3d':
        return AppVisualTheme.softClay;
      default:
        return AppVisualTheme.ivoryEditorial;
    }
  }
}

enum AppAppearance {
  system(id: 'system', label: 'System', themeMode: ThemeMode.system),
  light(id: 'light', label: 'Light', themeMode: ThemeMode.light),
  dark(id: 'dark', label: 'Dark', themeMode: ThemeMode.dark);

  const AppAppearance({
    required this.id,
    required this.label,
    required this.themeMode,
  });

  final String id;
  final String label;
  final ThemeMode themeMode;

  static AppAppearance fromId(String? value) {
    return AppAppearance.values.firstWhere(
      (item) => item.id == value,
      orElse: () => AppAppearance.system,
    );
  }
}

enum AppAccentColor {
  royalBlue(
    id: 'royal_blue',
    label: 'Royal Blue',
    swatchColor: Color(0xFF527FE8),
    lightAccent: Color(0xFF3B67D1),
    lightForeground: Color(0xFFFFFFFF),
    darkAccent: Color(0xFF6B93F0),
    darkForeground: Color(0xFF0E1526),
    lightSecondaryAccent: Color(0xFF2E54B0),
    darkSecondaryAccent: Color(0xFF3E63B8),
    lightComplementary: Color(0xFF286E68),
    darkComplementary: Color(0xFF6BBDB4),
  ),
  emerald(
    id: 'emerald',
    label: 'Emerald',
    swatchColor: Color(0xFF279B78),
    lightAccent: Color(0xFF1D7D60),
    lightForeground: Color(0xFFFFFFFF),
    darkAccent: Color(0xFF3BB892),
    darkForeground: Color(0xFF09211A),
    lightSecondaryAccent: Color(0xFF16614A),
    darkSecondaryAccent: Color(0xFF247A60),
    lightComplementary: Color(0xFF3C5C96),
    darkComplementary: Color(0xFF84A4DE),
  ),
  violet(
    id: 'violet',
    label: 'Violet',
    swatchColor: Color(0xFF8666D9),
    lightAccent: Color(0xFF6A4BC2),
    lightForeground: Color(0xFFFFFFFF),
    darkAccent: Color(0xFFA086EA),
    darkForeground: Color(0xFF171029),
    lightSecondaryAccent: Color(0xFF52389E),
    darkSecondaryAccent: Color(0xFF684BB8),
    lightComplementary: Color(0xFF9C661A),
    darkComplementary: Color(0xFFE0A858),
  ),
  amber(
    id: 'amber',
    label: 'Amber',
    swatchColor: Color(0xFFD69A36),
    lightAccent: Color(0xFFD69A36),
    lightForeground: Color(0xFF1B1408),
    darkAccent: Color(0xFFE0A645),
    darkForeground: Color(0xFF1B1408),
    lightSecondaryAccent: Color(0xFF946110),
    darkSecondaryAccent: Color(0xFF7D5312),
    lightComplementary: Color(0xFF2E5D75),
    darkComplementary: Color(0xFF7CB2CC),
  ),
  rose(
    id: 'rose',
    label: 'Rose',
    swatchColor: Color(0xFFD66F83),
    lightAccent: Color(0xFFB3475D),
    lightForeground: Color(0xFFFFFFFF),
    darkAccent: Color(0xFFE48698),
    darkForeground: Color(0xFF260D12),
    lightSecondaryAccent: Color(0xFF8F3346),
    darkSecondaryAccent: Color(0xFFA34357),
    lightComplementary: Color(0xFF2E6E64),
    darkComplementary: Color(0xFF6EC2B5),
  );

  const AppAccentColor({
    required this.id,
    required this.label,
    required this.swatchColor,
    required this.lightAccent,
    required this.lightForeground,
    required this.darkAccent,
    required this.darkForeground,
    required this.lightSecondaryAccent,
    required this.darkSecondaryAccent,
    required this.lightComplementary,
    required this.darkComplementary,
  });

  final String id;
  final String label;
  final Color swatchColor;
  final Color lightAccent;
  final Color lightForeground;
  final Color darkAccent;
  final Color darkForeground;
  final Color lightSecondaryAccent;
  final Color darkSecondaryAccent;
  final Color lightComplementary;
  final Color darkComplementary;

  static AppAccentColor fromId(String? value) {
    return AppAccentColor.values.firstWhere(
      (item) => item.id == value,
      orElse: () => AppAccentColor.royalBlue,
    );
  }
}
