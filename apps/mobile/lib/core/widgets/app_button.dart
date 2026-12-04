import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme_models.dart';
import '../theme/app_theme_tokens.dart';

enum AppButtonVariant {
  primary,
  secondary,
  outline,
  destructive,
  gameAction,
  // Quiet editorial link button without a physical pedestal.
  tertiary,
}

enum AppButtonSize { sm, md, lg }

/// Tactile 3D physical keycap/plaque button supporting Primary, Secondary,
/// Outline, Destructive, GameAction, and quiet Tertiary variants with full
/// default, hover, pressed, disabled, loading, and focus states.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.expanded = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expanded;
  final String? semanticLabel;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final isSoftClay = t.visualTheme == AppVisualTheme.softClay;
    final isGraphite = t.visualTheme == AppVisualTheme.graphitePress;

    final double minHeight = switch (widget.size) {
      AppButtonSize.sm => 44,
      AppButtonSize.md => 48,
      AppButtonSize.lg => 54,
    };

    final EdgeInsets padding = switch (widget.size) {
      AppButtonSize.sm => EdgeInsets.symmetric(
        horizontal: t.space3,
        vertical: t.space2,
      ),
      AppButtonSize.md => EdgeInsets.symmetric(
        horizontal: t.space4,
        vertical: t.space3,
      ),
      AppButtonSize.lg => EdgeInsets.symmetric(
        horizontal: t.space5,
        vertical: t.space3,
      ),
    };

    final double baseDepth = switch (widget.variant) {
      AppButtonVariant.primary => t.buttonDepth,
      AppButtonVariant.gameAction => t.buttonDepth + 1.0,
      AppButtonVariant.secondary => (t.buttonDepth - 0.5).clamp(2.0, 4.5),
      AppButtonVariant.destructive => t.buttonDepth,
      AppButtonVariant.outline => 1.5,
      AppButtonVariant.tertiary => 0.0,
    };

    final bool hasPedestal =
        baseDepth > 0 && (widget.onPressed != null || widget.isLoading);

    final Color topFace;
    final Color fg;
    final Color edgeColor;
    final Color rimColor;
    final Color catchlight;

    switch (widget.variant) {
      case AppButtonVariant.primary:
        topFace = _enabled
            ? (_hovered ? Color.lerp(t.accent, Colors.white, 0.08)! : t.accent)
            : (widget.isLoading
                  ? t.accent.withValues(alpha: 0.88)
                  : t.recessedSurface);
        fg = _enabled || widget.isLoading ? t.accentForeground : t.textDisabled;
        edgeColor = _enabled
            ? Color.lerp(t.accent, Colors.black, 0.22)!
            : t.border;
        rimColor = _enabled || widget.isLoading
            ? Color.lerp(t.accent, Colors.black, isGraphite ? 0.42 : 0.34)!
            : Colors.transparent;
        catchlight = _enabled
            ? Colors.white.withValues(alpha: isSoftClay ? 0.28 : 0.20)
            : Colors.transparent;

      case AppButtonVariant.gameAction:
        final Color gameBase = t.secondaryAccent;
        topFace = _enabled
            ? (_hovered ? Color.lerp(gameBase, Colors.white, 0.08)! : gameBase)
            : (widget.isLoading
                  ? gameBase.withValues(alpha: 0.88)
                  : t.recessedSurface);
        final bool darkFace = gameBase.computeLuminance() < 0.18;
        fg = _enabled || widget.isLoading
            ? (darkFace ? Colors.white : const Color(0xFF141413))
            : t.textDisabled;
        edgeColor = _enabled
            ? Color.lerp(gameBase, Colors.black, 0.26)!
            : t.border;
        rimColor = _enabled || widget.isLoading
            ? Color.lerp(gameBase, Colors.black, 0.42)!
            : Colors.transparent;
        catchlight = _enabled
            ? Colors.white.withValues(alpha: darkFace ? 0.22 : 0.30)
            : Colors.transparent;

      case AppButtonVariant.secondary:
        topFace = _enabled
            ? (_hovered
                  ? Color.lerp(t.raisedSurface, t.accent, 0.04)!
                  : t.raisedSurface)
            : t.recessedSurface;
        fg = _enabled ? t.textPrimary : t.textDisabled;
        edgeColor = _enabled ? t.borderStrong : t.divider;
        rimColor = _enabled
            ? Color.lerp(t.borderStrong, t.shadowKey, 0.35)!
            : Colors.transparent;
        catchlight = _enabled ? t.highlightEdge : Colors.transparent;

      case AppButtonVariant.outline:
        topFace = _enabled
            ? (_hovered
                  ? t.paperSurface
                  : t.paperSurface.withValues(alpha: 0.72))
            : Colors.transparent;
        fg = _enabled ? t.textPrimary : t.textDisabled;
        edgeColor = _enabled ? t.borderStrong : t.divider;
        rimColor = _enabled ? t.borderStrong : Colors.transparent;
        catchlight = _enabled
            ? t.highlightEdge.withValues(alpha: 0.5)
            : Colors.transparent;

      case AppButtonVariant.destructive:
        topFace = _enabled
            ? (_hovered ? Color.lerp(t.danger, Colors.white, 0.07)! : t.danger)
            : (widget.isLoading
                  ? t.danger.withValues(alpha: 0.85)
                  : t.recessedSurface);
        fg = _enabled || widget.isLoading ? Colors.white : t.textDisabled;
        edgeColor = _enabled
            ? Color.lerp(t.danger, Colors.black, 0.24)!
            : t.border;
        rimColor = _enabled || widget.isLoading
            ? Color.lerp(t.danger, Colors.black, 0.38)!
            : Colors.transparent;
        catchlight = _enabled
            ? Colors.white.withValues(alpha: 0.18)
            : Colors.transparent;

      case AppButtonVariant.tertiary:
        topFace = _hovered && _enabled
            ? t.recessedSurface.withValues(alpha: 0.7)
            : Colors.transparent;
        fg = _enabled ? t.accent : t.textDisabled;
        edgeColor = Colors.transparent;
        rimColor = Colors.transparent;
        catchlight = Colors.transparent;
    }

    final bool isDepressed = _pressed && _enabled;
    final double currentRim = hasPedestal
        ? (isDepressed ? 0.5 : (_hovered ? baseDepth + 0.5 : baseDepth))
        : 0.0;
    final double translateY = hasPedestal
        ? (isDepressed ? (baseDepth - 0.5) : (_hovered ? -0.5 : 0.0))
        : 0.0;

    final List<BoxShadow> shadows = !hasPedestal
        ? const []
        : [
            BoxShadow(
              color: rimColor,
              offset: Offset(0, currentRim),
              blurRadius: 0,
            ),
            if (!isDepressed)
              BoxShadow(
                color: t.shadowAmbient,
                offset: Offset(0, currentRim + 3),
                blurRadius: 8,
              ),
          ];

    final Border? border = edgeColor == Colors.transparent
        ? null
        : Border.all(
            color: _focused ? t.focus : edgeColor,
            width: _focused
                ? 2.0
                : (widget.variant == AppButtonVariant.gameAction
                      ? t.borderWidth + 0.25
                      : t.borderWidth),
          );

    final double radius = widget.variant == AppButtonVariant.gameAction
        ? t.radiusMd
        : t.radiusSm;

    final Widget contentRow = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
          SizedBox(width: t.space2),
        ] else if (widget.leadingIcon != null) ...[
          Icon(widget.leadingIcon, size: 18, color: fg),
          SizedBox(width: t.space2),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.labelStyle.copyWith(
              color: fg,
              letterSpacing: widget.variant == AppButtonVariant.gameAction
                  ? 0.4
                  : 0.2,
            ),
          ),
        ),
        if (widget.trailingIcon != null && !widget.isLoading) ...[
          SizedBox(width: t.space2),
          Icon(widget.trailingIcon, size: 18, color: fg),
        ],
      ],
    );

    final Widget keycap = AnimatedContainer(
      duration: reducedMotion ? Duration.zero : t.fastDuration,
      curve: t.standardCurve,
      constraints: BoxConstraints(minHeight: minHeight, minWidth: 48),
      transform: Matrix4.translationValues(0, translateY, 0),
      decoration: BoxDecoration(
        color: topFace,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((radius - 1).clamp(0, 999)),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (catchlight != Colors.transparent && !isDepressed)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 1.2,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: catchlight),
                ),
              ),
            Padding(padding: padding, child: contentRow),
          ],
        ),
      ),
    );

    final Widget interactive = Semantics(
      button: true,
      enabled: _enabled,
      focused: _focused,
      label: widget.semanticLabel ?? widget.label,
      child: FocusableActionDetector(
        enabled: _enabled,
        onShowFocusHighlight: (focused) => setState(() => _focused = focused),
        onShowHoverHighlight: (hovered) => setState(() => _hovered = hovered),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (_enabled) {
                HapticFeedback.selectionClick();
                widget.onPressed?.call();
              }
              return null;
            },
          ),
        },
        child: MouseRegion(
          cursor: _enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
            onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
            onTapCancel: _enabled
                ? () => setState(() => _pressed = false)
                : null,
            onTap: _enabled
                ? () {
                    HapticFeedback.selectionClick();
                    widget.onPressed?.call();
                  }
                : null,
            child: Padding(
              padding: EdgeInsets.only(bottom: hasPedestal ? 2 : 0),
              child: keycap,
            ),
          ),
        ),
      ),
    );

    return widget.expanded
        ? SizedBox(width: double.infinity, child: interactive)
        : interactive;
  }
}

/// Tactile 3D compact icon keycap button (Icon button variant of the design system).
class AppIconButton extends StatefulWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.backgroundColor,
    this.variant = AppButtonVariant.secondary,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? backgroundColor;
  final AppButtonVariant variant;

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final Color bg =
        widget.backgroundColor ??
        switch (widget.variant) {
          AppButtonVariant.primary => _enabled ? t.accent : t.recessedSurface,
          AppButtonVariant.destructive =>
            _enabled ? t.danger : t.recessedSurface,
          _ =>
            _enabled
                ? (_hovered
                      ? Color.lerp(t.raisedSurface, t.accent, 0.05)!
                      : t.raisedSurface)
                : t.recessedSurface,
        };

    final Color fg =
        widget.color ??
        switch (widget.variant) {
          AppButtonVariant.primary =>
            _enabled ? t.accentForeground : t.textDisabled,
          AppButtonVariant.destructive =>
            _enabled ? Colors.white : t.textDisabled,
          _ => _enabled ? t.textPrimary : t.textDisabled,
        };

    final double baseDepth = _enabled
        ? (t.buttonDepth - 0.5).clamp(1.8, 3.5)
        : 0.0;
    final bool isDepressed = _pressed && _enabled;
    final double rimOffset = _enabled ? (isDepressed ? 0.5 : baseDepth) : 0.0;
    final double translateY = _enabled
        ? (isDepressed ? (baseDepth - 0.5) : (_hovered ? -0.5 : 0.0))
        : 0.0;

    final Color rimColor = widget.variant == AppButtonVariant.primary
        ? Color.lerp(t.accent, Colors.black, 0.36)!
        : Color.lerp(t.borderStrong, t.shadowKey, 0.35)!;

    return Semantics(
      button: true,
      enabled: _enabled,
      focused: _focused,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        child: FocusableActionDetector(
          enabled: _enabled,
          onShowFocusHighlight: (focused) => setState(() => _focused = focused),
          onShowHoverHighlight: (hovered) => setState(() => _hovered = hovered),
          child: MouseRegion(
            cursor: _enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: GestureDetector(
              onTapDown: _enabled
                  ? (_) => setState(() => _pressed = true)
                  : null,
              onTapUp: _enabled
                  ? (_) => setState(() => _pressed = false)
                  : null,
              onTapCancel: _enabled
                  ? () => setState(() => _pressed = false)
                  : null,
              onTap: _enabled
                  ? () {
                      HapticFeedback.selectionClick();
                      widget.onPressed?.call();
                    }
                  : null,
              child: Padding(
                padding: EdgeInsets.only(bottom: _enabled ? 2 : 0),
                child: AnimatedContainer(
                  duration: reducedMotion ? Duration.zero : t.fastDuration,
                  curve: t.standardCurve,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  transform: Matrix4.translationValues(0, translateY, 0),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(t.radiusSm),
                    border: Border.all(
                      color: _focused
                          ? t.focus
                          : (_enabled ? t.borderStrong : t.divider),
                      width: _focused ? 2.0 : t.borderWidth,
                    ),
                    boxShadow: _enabled
                        ? [
                            BoxShadow(
                              color: rimColor,
                              offset: Offset(0, rimOffset),
                              blurRadius: 0,
                            ),
                            if (!isDepressed)
                              BoxShadow(
                                color: t.shadowAmbient,
                                offset: Offset(0, rimOffset + 2),
                                blurRadius: 6,
                              ),
                          ]
                        : const [],
                  ),
                  alignment: Alignment.center,
                  child: Icon(widget.icon, size: 20, color: fg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
