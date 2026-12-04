import 'package:flutter/material.dart';
import 'app_theme_models.dart';

/// Semantic material, typography, depth, and motion tokens shared across
/// every theme and screen.
@immutable
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  const AppThemeTokens({
    required this.visualTheme,
    required this.brightness,
    required this.background,
    required this.primarySurface,
    required this.secondarySurface,
    required this.paperSurface,
    required this.raisedSurface,
    required this.recessedSurface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.border,
    required this.borderStrong,
    required this.divider,
    required this.accent,
    required this.accentForeground,
    required this.secondaryAccent,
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
    required this.shadowAmbient,
    required this.shadowKey,
    required this.highlightEdge,
    required this.elevationFlat,
    required this.elevationRaised,
    required this.elevationFloating,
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
    required this.buttonDepth,
    required this.paperGrainOpacity,
    required this.displayStyle,
    required this.headlineStyle,
    required this.titleStyle,
    required this.bodyStyle,
    required this.labelStyle,
    required this.captionStyle,
    required this.codeDisplayStyle,
    required this.fastDuration,
    required this.normalDuration,
    required this.expressiveDuration,
    required this.standardCurve,
    required this.emphasizedCurve,
  });

  final AppVisualTheme visualTheme;
  final Brightness brightness;

  // Material surfaces
  final Color background;
  final Color primarySurface;
  final Color secondarySurface;
  final Color paperSurface;
  final Color raisedSurface;
  final Color recessedSurface;

  // Compatibility aliases for existing feature screens
  Color get surface => primarySurface;
  Color get surfaceElevated => raisedSurface;
  Color get surfaceSubtle => recessedSurface;
  Color get shadowSoft => shadowAmbient;
  Color get shadowStrong => shadowKey;
  double get chunkyDepth => buttonDepth;
  Color get heroStart => paperSurface;
  Color get heroEnd => secondarySurface;

  // Ink & text
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;

  // Borders & hairlines
  final Color border;
  final Color borderStrong;
  final Color divider;

  // Brand & accents
  final Color accent;
  final Color accentForeground;
  final Color secondaryAccent;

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

  // Focus & modal scrim
  final Color focus;
  final Color overlay;

  // Physical depth & lighting
  final Color shadowAmbient;
  final Color shadowKey;
  final Color highlightEdge;
  final double elevationFlat;
  final double elevationRaised;
  final double elevationFloating;
  final double borderWidth;
  final double buttonDepth;
  final double paperGrainOpacity;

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

  // Typography roles
  final TextStyle displayStyle;
  final TextStyle headlineStyle;
  final TextStyle titleStyle;
  final TextStyle bodyStyle;
  final TextStyle labelStyle;
  final TextStyle captionStyle;
  final TextStyle codeDisplayStyle;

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
    Color? primarySurface,
    Color? secondarySurface,
    Color? paperSurface,
    Color? raisedSurface,
    Color? recessedSurface,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? border,
    Color? borderStrong,
    Color? divider,
    Color? accent,
    Color? accentForeground,
    Color? secondaryAccent,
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
    Color? shadowAmbient,
    Color? shadowKey,
    Color? highlightEdge,
    double? elevationFlat,
    double? elevationRaised,
    double? elevationFloating,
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
    double? buttonDepth,
    double? paperGrainOpacity,
    TextStyle? displayStyle,
    TextStyle? headlineStyle,
    TextStyle? titleStyle,
    TextStyle? bodyStyle,
    TextStyle? labelStyle,
    TextStyle? captionStyle,
    TextStyle? codeDisplayStyle,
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
      primarySurface: primarySurface ?? this.primarySurface,
      secondarySurface: secondarySurface ?? this.secondarySurface,
      paperSurface: paperSurface ?? this.paperSurface,
      raisedSurface: raisedSurface ?? this.raisedSurface,
      recessedSurface: recessedSurface ?? this.recessedSurface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      divider: divider ?? this.divider,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      secondaryAccent: secondaryAccent ?? this.secondaryAccent,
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
      shadowAmbient: shadowAmbient ?? this.shadowAmbient,
      shadowKey: shadowKey ?? this.shadowKey,
      highlightEdge: highlightEdge ?? this.highlightEdge,
      elevationFlat: elevationFlat ?? this.elevationFlat,
      elevationRaised: elevationRaised ?? this.elevationRaised,
      elevationFloating: elevationFloating ?? this.elevationFloating,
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
      buttonDepth: buttonDepth ?? this.buttonDepth,
      paperGrainOpacity: paperGrainOpacity ?? this.paperGrainOpacity,
      displayStyle: displayStyle ?? this.displayStyle,
      headlineStyle: headlineStyle ?? this.headlineStyle,
      titleStyle: titleStyle ?? this.titleStyle,
      bodyStyle: bodyStyle ?? this.bodyStyle,
      labelStyle: labelStyle ?? this.labelStyle,
      captionStyle: captionStyle ?? this.captionStyle,
      codeDisplayStyle: codeDisplayStyle ?? this.codeDisplayStyle,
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
      primarySurface: Color.lerp(primarySurface, other.primarySurface, t)!,
      secondarySurface: Color.lerp(
        secondarySurface,
        other.secondarySurface,
        t,
      )!,
      paperSurface: Color.lerp(paperSurface, other.paperSurface, t)!,
      raisedSurface: Color.lerp(raisedSurface, other.raisedSurface, t)!,
      recessedSurface: Color.lerp(recessedSurface, other.recessedSurface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentForeground: Color.lerp(
        accentForeground,
        other.accentForeground,
        t,
      )!,
      secondaryAccent: Color.lerp(secondaryAccent, other.secondaryAccent, t)!,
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
      shadowAmbient: Color.lerp(shadowAmbient, other.shadowAmbient, t)!,
      shadowKey: Color.lerp(shadowKey, other.shadowKey, t)!,
      highlightEdge: Color.lerp(highlightEdge, other.highlightEdge, t)!,
      elevationFlat: elevationFlat + (other.elevationFlat - elevationFlat) * t,
      elevationRaised:
          elevationRaised + (other.elevationRaised - elevationRaised) * t,
      elevationFloating:
          elevationFloating + (other.elevationFloating - elevationFloating) * t,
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
      buttonDepth: buttonDepth + (other.buttonDepth - buttonDepth) * t,
      paperGrainOpacity:
          paperGrainOpacity + (other.paperGrainOpacity - paperGrainOpacity) * t,
      displayStyle: TextStyle.lerp(displayStyle, other.displayStyle, t)!,
      headlineStyle: TextStyle.lerp(headlineStyle, other.headlineStyle, t)!,
      titleStyle: TextStyle.lerp(titleStyle, other.titleStyle, t)!,
      bodyStyle: TextStyle.lerp(bodyStyle, other.bodyStyle, t)!,
      labelStyle: TextStyle.lerp(labelStyle, other.labelStyle, t)!,
      captionStyle: TextStyle.lerp(captionStyle, other.captionStyle, t)!,
      codeDisplayStyle: TextStyle.lerp(
        codeDisplayStyle,
        other.codeDisplayStyle,
        t,
      )!,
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
