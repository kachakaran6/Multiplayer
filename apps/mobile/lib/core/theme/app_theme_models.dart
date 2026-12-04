import 'package:flutter/material.dart';

enum AppVisualTheme {
  minimalist(
    id: 'minimalist',
    label: 'Minimalist',
    description: 'Calm, crisp surfaces with restrained contrast',
  ),
  chunky3d(
    id: 'chunky3d',
    label: 'Chunky 3D',
    description: 'Tactile, layered controls with physical depth',
  ),
  aurora(
    id: 'aurora',
    label: 'Aurora',
    description: 'Atmospheric midnight and mist with luminous edges',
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
    return AppVisualTheme.values.firstWhere(
      (item) => item.id == value,
      orElse: () => AppVisualTheme.minimalist,
    );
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
