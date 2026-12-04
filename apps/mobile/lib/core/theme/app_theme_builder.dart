import 'package:flutter/material.dart';
import 'app_theme_models.dart';
import 'theme_palettes.dart';

class AppThemeBuilder {
  const AppThemeBuilder._();

  static ThemeData build(
    AppVisualTheme visualTheme,
    Brightness brightness, [
    AppAccentColor accentColor = AppAccentColor.royalBlue,
  ]) {
    final tokens = ThemePalettes.resolve(visualTheme, brightness, accentColor);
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
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: tokens.accent,
        selectionColor: tokens.accent.withValues(alpha: 0.24),
        selectionHandleColor: tokens.accent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: tokens.accent,
        linearTrackColor: tokens.recessedSurface,
        circularTrackColor: tokens.recessedSurface,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return tokens.textDisabled;
          }
          if (states.contains(WidgetState.selected)) {
            return tokens.accentForeground;
          }
          return tokens.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return tokens.recessedSurface;
          }
          if (states.contains(WidgetState.selected)) {
            return tokens.accent;
          }
          return tokens.recessedSurface;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.accent;
          }
          return tokens.borderStrong;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.accent;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(tokens.accentForeground),
        side: BorderSide(color: tokens.borderStrong, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.accent;
          }
          return tokens.textSecondary;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: tokens.accent,
        inactiveTrackColor: tokens.recessedSurface,
        thumbColor: tokens.accent,
        overlayColor: tokens.accent.withValues(alpha: 0.16),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.raisedSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          side: BorderSide(
            color: tokens.borderStrong,
            width: tokens.borderWidth,
          ),
        ),
        titleTextStyle: tokens.headlineStyle,
        contentTextStyle: tokens.bodyStyle.copyWith(
          color: tokens.textSecondary,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.paperSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(tokens.radiusLg),
          ),
          side: BorderSide(
            color: tokens.borderStrong,
            width: tokens.borderWidth,
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: tokens.raisedSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          side: BorderSide(
            color: tokens.borderStrong,
            width: tokens.borderWidth,
          ),
        ),
        textStyle: tokens.bodyStyle,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: tokens.bodyStyle,
        menuStyle: MenuStyle(
          backgroundColor: WidgetStateProperty.all(tokens.raisedSurface),
          surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
        ),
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
