import 'package:flutter/material.dart';

enum AppVisualTheme {
  ivoryEditorial(
    id: 'ivory_editorial',
    label: 'Ivory Editorial',
    description: 'Warm ivory stationery, crisp ink, and muted terracotta',
  ),
  graphitePress(
    id: 'graphite_press',
    label: 'Graphite Press',
    description: 'Deep letterpress graphite, carbon slate, and brass accents',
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
