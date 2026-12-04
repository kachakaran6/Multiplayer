import 'package:flutter/material.dart';
import '../theme/app_theme_models.dart';
import '../theme/app_theme_tokens.dart';

enum AppSurfaceVariant { standard, elevated, subtle, hero }

class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.variant = AppSurfaceVariant.standard,
    this.padding,
    this.borderRadius,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final AppSurfaceVariant variant;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final radius = borderRadius ?? t.radiusMd;
    final isChunky = t.visualTheme == AppVisualTheme.softClay;
    final isAurora = t.visualTheme == AppVisualTheme.graphitePress;

    final Color bg = switch (variant) {
      AppSurfaceVariant.standard => t.surface,
      AppSurfaceVariant.elevated => t.surfaceElevated,
      AppSurfaceVariant.subtle => t.surfaceSubtle,
      AppSurfaceVariant.hero => t.surfaceElevated,
    };

    final Gradient? gradient =
        variant == AppSurfaceVariant.hero && (isAurora || isChunky)
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [t.heroStart, t.heroEnd],
          )
        : null;

    final List<BoxShadow> shadows = switch (variant) {
      AppSurfaceVariant.subtle => const [],
      _ =>
        isChunky
            ? [
                BoxShadow(
                  color: t.shadowStrong,
                  offset: const Offset(0, 4),
                  blurRadius: 0,
                ),
              ]
            : [
                BoxShadow(
                  color: t.shadowSoft,
                  offset: const Offset(0, 6),
                  blurRadius: 18,
                ),
              ],
    };

    final decoration = BoxDecoration(
      color: gradient == null ? bg : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color:
            borderColor ??
            (variant == AppSurfaceVariant.hero && isAurora
                ? t.accent.withValues(alpha: 0.35)
                : t.border),
        width: t.borderWidth,
      ),
      boxShadow: shadows,
    );

    final content = Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: padding ?? EdgeInsets.all(t.space4),
        child: child,
      ),
    );

    if (onTap == null) {
      return AnimatedContainer(
        duration: t.normalDuration,
        curve: t.standardCurve,
        decoration: decoration,
        child: content,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(decoration: decoration, child: content),
      ),
    );
  }
}
