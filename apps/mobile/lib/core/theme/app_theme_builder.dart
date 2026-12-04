import 'package:flutter/material.dart';
import 'app_theme_models.dart';
import 'theme_palettes.dart';

class AppThemeBuilder {
  const AppThemeBuilder._();

  static ThemeData build(AppVisualTheme visualTheme, Brightness brightness) {
    final tokens = ThemePalettes.resolve(visualTheme, brightness);
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.accent,
      onPrimary: tokens.accentForeground,
      secondary: tokens.secondaryAccent,
      onSecondary: tokens.accentForeground,
      error: tokens.danger,
      onError: Colors.white,
      surface: tokens.primarySurface,
      onSurface: tokens.textPrimary,
      surfaceContainerHighest: tokens.recessedSurface,
      onSurfaceVariant: tokens.textSecondary,
      outline: tokens.border,
      outlineVariant: tokens.divider,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.background,
      canvasColor: tokens.background,
      dividerColor: tokens.divider,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: TextTheme(
        displaySmall: tokens.displayStyle,
        headlineSmall: tokens.headlineStyle,
        titleMedium: tokens.titleStyle,
        bodyMedium: tokens.bodyStyle,
        labelLarge: tokens.labelStyle,
        bodySmall: tokens.captionStyle,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.background,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: tokens.titleStyle,
      ),
      dividerTheme: DividerThemeData(
        color: tokens.divider,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? tokens.raisedSurface : tokens.textPrimary,
        contentTextStyle: tokens.bodyStyle.copyWith(
          color: isDark ? tokens.textPrimary : tokens.primarySurface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusSm),
        ),
      ),
      extensions: [tokens],
    );
  }
}
