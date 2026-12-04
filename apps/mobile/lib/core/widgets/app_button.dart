import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme_models.dart';
import '../theme/app_theme_tokens.dart';

enum AppButtonVariant { primary, secondary, tertiary, destructive }

enum AppButtonSize { sm, md, lg }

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

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final isChunky = t.visualTheme == AppVisualTheme.softClay;
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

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

    final Color bg;
    final Color fg;
    final Color borderColor;
    final Color lipColor;

    switch (widget.variant) {
      case AppButtonVariant.primary:
        bg = _enabled ? t.accent : t.surfaceSubtle;
        fg = _enabled ? t.accentForeground : t.textDisabled;
        borderColor = isChunky ? t.border : bg;
        lipColor = isChunky
            ? (_enabled ? Color.lerp(t.accent, Colors.black, 0.32)! : t.border)
            : Colors.transparent;
      case AppButtonVariant.secondary:
        bg = _enabled ? t.surfaceElevated : t.surfaceSubtle;
        fg = _enabled ? t.textPrimary : t.textDisabled;
        borderColor = t.border;
        lipColor = isChunky ? t.shadowStrong : Colors.transparent;
      case AppButtonVariant.tertiary:
        bg = Colors.transparent;
        fg = _enabled ? t.accent : t.textDisabled;
        borderColor = Colors.transparent;
        lipColor = Colors.transparent;
      case AppButtonVariant.destructive:
        bg = _enabled ? t.danger : t.surfaceSubtle;
        fg = _enabled ? Colors.white : t.textDisabled;
        borderColor = isChunky ? t.border : bg;
        lipColor = isChunky
            ? (_enabled ? Color.lerp(t.danger, Colors.black, 0.32)! : t.border)
            : Colors.transparent;
    }

    final bool showLip =
        isChunky && widget.variant != AppButtonVariant.tertiary;
    final double lipOffset = showLip
        ? (_pressed && _enabled ? 1 : t.chunkyDepth)
        : 0;
    final double translateY = showLip && _pressed && _enabled
        ? (t.chunkyDepth - 1)
        : 0;

    final widgetChild = Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      child: GestureDetector(
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        onTap: _enabled
            ? () {
                HapticFeedback.selectionClick();
                widget.onPressed?.call();
              }
            : null,
        child: AnimatedContainer(
          duration: reducedMotion ? Duration.zero : t.fastDuration,
          curve: t.standardCurve,
          constraints: BoxConstraints(minHeight: minHeight, minWidth: 48),
          transform: Matrix4.translationValues(0, translateY, 0),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(t.radiusSm),
            border: borderColor == Colors.transparent
                ? null
                : Border.all(color: borderColor, width: t.borderWidth),
            boxShadow: showLip
                ? [
                    BoxShadow(
                      color: lipColor,
                      offset: Offset(0, lipOffset),
                      blurRadius: 0,
                    ),
                  ]
                : (widget.variant == AppButtonVariant.primary && _enabled)
                ? [
                    BoxShadow(
                      color: t.accent.withValues(alpha: 0.22),
                      offset: const Offset(0, 6),
                      blurRadius: 14,
                    ),
                  ]
                : const [],
          ),
          padding: padding,
          child: Row(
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
                  style: t.labelStyle.copyWith(color: fg),
                ),
              ),
              if (widget.trailingIcon != null && !widget.isLoading) ...[
                SizedBox(width: t.space2),
                Icon(widget.trailingIcon, size: 18, color: fg),
              ],
            ],
          ),
        ),
      ),
    );

    return widget.expanded
        ? SizedBox(width: double.infinity, child: widgetChild)
        : widgetChild;
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.backgroundColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: backgroundColor ?? t.surfaceSubtle,
          borderRadius: BorderRadius.circular(t.radiusSm),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(t.radiusSm),
            child: Container(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(t.radiusSm),
                border: Border.all(
                  color: t.border,
                  width: t.borderWidth > 1 ? 1.5 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 20,
                color: onPressed == null
                    ? t.textDisabled
                    : (color ?? t.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
