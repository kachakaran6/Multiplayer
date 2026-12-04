import 'package:flutter/material.dart';
import 'app_theme_models.dart';

/// Semantic design tokens shared across all themes and future games.
@immutable
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  const AppThemeTokens({
    required this.visualTheme,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.border,
    required this.divider,
    required this.accent,
    required this.accentForeground,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.playerX,
    required this.playerO,
    required this.win,
    required this.draw,
    required this.focus,
    required this.overlay,
    required this.shadowSoft,
    required this.shadowStrong,
    required this.radiusXs,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusPill,
    required this.space1,
    required this.space2,
    required this.space3,
    required this.space4,
    required this.space5,
    required this.space6,
    required this.space7,
    required this.space8,
    required this.borderWidth,
    required this.chunkyDepth,
    required this.heroStart,
    required this.heroEnd,
    required this.displayStyle,
    required this.headlineStyle,
    required this.titleStyle,
    required this.bodyStyle,
    required this.labelStyle,
    required this.captionStyle,
    required this.fastDuration,
    required this.normalDuration,
    required this.expressiveDuration,
    required this.standardCurve,
    required this.emphasizedCurve,
  });

  final AppVisualTheme visualTheme;
  final Brightness brightness;

  // Surface & canvas
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSubtle;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;

  // Strokes
  final Color border;
  final Color divider;

  // Brand & interactive
  final Color accent;
  final Color accentForeground;

  // Semantic feedback
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  // Game semantic tokens
  final Color playerX;
  final Color playerO;
  final Color win;
  final Color draw;

  // Focus & overlays
  final Color focus;
  final Color overlay;

  // Shadows
  final Color shadowSoft;
  final Color shadowStrong;

  // Radii
  final double radiusXs;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusPill;

  // Spacing scale
  final double space1;
  final double space2;
  final double space3;
  final double space4;
  final double space5;
  final double space6;
  final double space7;
  final double space8;

  // Theme-specific structural modifiers
  final double borderWidth;
  final double chunkyDepth;
  final Color heroStart;
  final Color heroEnd;

  // Typography roles
  final TextStyle displayStyle;
  final TextStyle headlineStyle;
  final TextStyle titleStyle;
  final TextStyle bodyStyle;
  final TextStyle labelStyle;
  final TextStyle captionStyle;

  // Motion
  final Duration fastDuration;
  final Duration normalDuration;
  final Duration expressiveDuration;
  final Curve standardCurve;
  final Curve emphasizedCurve;

  TextStyle get tabularNumericTitle =>
      titleStyle.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  TextStyle get tabularNumericHeadline => headlineStyle.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextStyle get tabularNumericBody =>
      bodyStyle.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  static AppThemeTokens of(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeTokens>();
    assert(ext != null, 'AppThemeTokens must be registered on ThemeData');
    return ext!;
  }

  @override
  AppThemeTokens copyWith({
    AppVisualTheme? visualTheme,
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? border,
    Color? divider,
    Color? accent,
    Color? accentForeground,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
    Color? playerX,
    Color? playerO,
    Color? win,
    Color? draw,
    Color? focus,
    Color? overlay,
    Color? shadowSoft,
    Color? shadowStrong,
    double? radiusXs,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusPill,
    double? space1,
    double? space2,
    double? space3,
    double? space4,
    double? space5,
    double? space6,
    double? space7,
    double? space8,
    double? borderWidth,
    double? chunkyDepth,
    Color? heroStart,
    Color? heroEnd,
    TextStyle? displayStyle,
    TextStyle? headlineStyle,
    TextStyle? titleStyle,
    TextStyle? bodyStyle,
    TextStyle? labelStyle,
    TextStyle? captionStyle,
    Duration? fastDuration,
    Duration? normalDuration,
    Duration? expressiveDuration,
    Curve? standardCurve,
    Curve? emphasizedCurve,
  }) {
    return AppThemeTokens(
      visualTheme: visualTheme ?? this.visualTheme,
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      playerX: playerX ?? this.playerX,
      playerO: playerO ?? this.playerO,
      win: win ?? this.win,
      draw: draw ?? this.draw,
      focus: focus ?? this.focus,
      overlay: overlay ?? this.overlay,
      shadowSoft: shadowSoft ?? this.shadowSoft,
      shadowStrong: shadowStrong ?? this.shadowStrong,
      radiusXs: radiusXs ?? this.radiusXs,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusPill: radiusPill ?? this.radiusPill,
      space1: space1 ?? this.space1,
      space2: space2 ?? this.space2,
      space3: space3 ?? this.space3,
      space4: space4 ?? this.space4,
      space5: space5 ?? this.space5,
      space6: space6 ?? this.space6,
      space7: space7 ?? this.space7,
      space8: space8 ?? this.space8,
      borderWidth: borderWidth ?? this.borderWidth,
      chunkyDepth: chunkyDepth ?? this.chunkyDepth,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      displayStyle: displayStyle ?? this.displayStyle,
      headlineStyle: headlineStyle ?? this.headlineStyle,
      titleStyle: titleStyle ?? this.titleStyle,
      bodyStyle: bodyStyle ?? this.bodyStyle,
      labelStyle: labelStyle ?? this.labelStyle,
      captionStyle: captionStyle ?? this.captionStyle,
      fastDuration: fastDuration ?? this.fastDuration,
      normalDuration: normalDuration ?? this.normalDuration,
      expressiveDuration: expressiveDuration ?? this.expressiveDuration,
      standardCurve: standardCurve ?? this.standardCurve,
      emphasizedCurve: emphasizedCurve ?? this.emphasizedCurve,
    );
  }

  @override
  AppThemeTokens lerp(covariant AppThemeTokens? other, double t) {
    if (other == null) return this;
    return AppThemeTokens(
      visualTheme: t < 0.5 ? visualTheme : other.visualTheme,
      brightness: t < 0.5 ? brightness : other.brightness,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentForeground: Color.lerp(
        accentForeground,
        other.accentForeground,
        t,
      )!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
      playerX: Color.lerp(playerX, other.playerX, t)!,
      playerO: Color.lerp(playerO, other.playerO, t)!,
      win: Color.lerp(win, other.win, t)!,
      draw: Color.lerp(draw, other.draw, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
      shadowSoft: Color.lerp(shadowSoft, other.shadowSoft, t)!,
      shadowStrong: Color.lerp(shadowStrong, other.shadowStrong, t)!,
      radiusXs: radiusXs + (other.radiusXs - radiusXs) * t,
      radiusSm: radiusSm + (other.radiusSm - radiusSm) * t,
      radiusMd: radiusMd + (other.radiusMd - radiusMd) * t,
      radiusLg: radiusLg + (other.radiusLg - radiusLg) * t,
      radiusPill: radiusPill + (other.radiusPill - radiusPill) * t,
      space1: space1,
      space2: space2,
      space3: space3,
      space4: space4,
      space5: space5,
      space6: space6,
      space7: space7,
      space8: space8,
      borderWidth: borderWidth + (other.borderWidth - borderWidth) * t,
      chunkyDepth: chunkyDepth + (other.chunkyDepth - chunkyDepth) * t,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      displayStyle: TextStyle.lerp(displayStyle, other.displayStyle, t)!,
      headlineStyle: TextStyle.lerp(headlineStyle, other.headlineStyle, t)!,
      titleStyle: TextStyle.lerp(titleStyle, other.titleStyle, t)!,
      bodyStyle: TextStyle.lerp(bodyStyle, other.bodyStyle, t)!,
      labelStyle: TextStyle.lerp(labelStyle, other.labelStyle, t)!,
      captionStyle: TextStyle.lerp(captionStyle, other.captionStyle, t)!,
      fastDuration: t < 0.5 ? fastDuration : other.fastDuration,
      normalDuration: t < 0.5 ? normalDuration : other.normalDuration,
      expressiveDuration: t < 0.5
          ? expressiveDuration
          : other.expressiveDuration,
      standardCurve: t < 0.5 ? standardCurve : other.standardCurve,
      emphasizedCurve: t < 0.5 ? emphasizedCurve : other.emphasizedCurve,
    );
  }
}
