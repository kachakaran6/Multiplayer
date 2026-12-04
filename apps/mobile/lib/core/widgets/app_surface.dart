import 'package:flutter/material.dart';
import '../theme/app_theme_tokens.dart';
import '../theme/paper_material.dart';

enum AppSurfaceVariant {
  paper,
  raised,
  recessed,
  // Legacy aliases retained so screen upgrades can proceed cleanly per phase.
  standard,
  elevated,
  subtle,
  hero,
}

/// Editorial surface built on layered stationery tones, hairline borders,
/// subtle ambient+key shadows, and restrained paper grain.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.variant = AppSurfaceVariant.paper,
    this.padding,
    this.borderRadius,
    this.borderColor,
    this.showGrain,
    this.onTap,
  });

  final Widget child;
  final AppSurfaceVariant variant;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final Color? borderColor;
  final bool? showGrain;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final radius = borderRadius ?? t.radiusMd;
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final Color bg = switch (variant) {
      AppSurfaceVariant.paper || AppSurfaceVariant.standard => t.paperSurface,
      AppSurfaceVariant.raised ||
      AppSurfaceVariant.elevated ||
      AppSurfaceVariant.hero => t.raisedSurface,
      AppSurfaceVariant.recessed ||
      AppSurfaceVariant.subtle => t.recessedSurface,
    };

    final Color resolvedBorder =
        borderColor ??
        switch (variant) {
          AppSurfaceVariant.hero => t.borderStrong,
          AppSurfaceVariant.raised || AppSurfaceVariant.elevated => t.border,
          AppSurfaceVariant.recessed || AppSurfaceVariant.subtle => t.divider,
          AppSurfaceVariant.paper || AppSurfaceVariant.standard => t.border,
        };

    final List<BoxShadow> shadows = switch (variant) {
      AppSurfaceVariant.recessed || AppSurfaceVariant.subtle => const [],
      AppSurfaceVariant.paper ||
      AppSurfaceVariant.standard => PaperDepth.raised(t),
      AppSurfaceVariant.raised ||
      AppSurfaceVariant.elevated => PaperDepth.raised(t),
      AppSurfaceVariant.hero => PaperDepth.floating(t),
    };

    final bool paintGrain =
        showGrain ??
        (variant != AppSurfaceVariant.recessed &&
            variant != AppSurfaceVariant.subtle &&
            t.paperGrainOpacity > 0);

    final Widget innerContent = Padding(
      padding: padding ?? EdgeInsets.all(t.space4),
      child: child,
    );

    final Widget framedBody = ClipRRect(
      borderRadius: BorderRadius.circular(
        (radius - t.borderWidth).clamp(0, 999),
      ),
      child: PaperGrainOverlay(
        enabled: paintGrain,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (variant == AppSurfaceVariant.raised ||
                variant == AppSurfaceVariant.elevated ||
                variant == AppSurfaceVariant.hero)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: t.highlightEdge),
                ),
              ),
            Material(type: MaterialType.transparency, child: innerContent),
          ],
        ),
      ),
    );

    final decoration = BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: resolvedBorder, width: t.borderWidth),
      boxShadow: shadows,
    );

    if (onTap == null) {
      return AnimatedContainer(
        duration: reducedMotion ? Duration.zero : t.normalDuration,
        curve: t.standardCurve,
        decoration: decoration,
        child: framedBody,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(decoration: decoration, child: framedBody),
      ),
    );
  }
}

/// Crisp editorial horizontal hairline divider with an optional section label.
class EditorialRule extends StatelessWidget {
  const EditorialRule({super.key, this.label, this.spacing});

  final String? label;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final vSpace = spacing ?? t.space3;

    if (label == null || label!.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: vSpace),
        child: Divider(height: 1, thickness: 1, color: t.divider),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: vSpace),
      child: Row(
        children: [
          Expanded(child: Divider(height: 1, thickness: 1, color: t.divider)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: t.space3),
            child: Text(
              label!.toUpperCase(),
              style: t.captionStyle.copyWith(
                color: t.textSecondary,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.4,
              ),
            ),
          ),
          Expanded(child: Divider(height: 1, thickness: 1, color: t.divider)),
        ],
      ),
    );
  }
}
