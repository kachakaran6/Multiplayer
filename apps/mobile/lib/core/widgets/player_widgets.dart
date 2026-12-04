import 'package:flutter/material.dart';
import '../theme/app_theme_tokens.dart';
import 'app_surface.dart';

enum ConnectionStatus { connected, reconnecting, offline }

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.accentColor,
    this.isGuest = false,
  });

  final String name;
  final double size;
  final Color? accentColor;
  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    final bg =
        accentColor ??
        (isGuest ? t.surfaceSubtle : t.accent.withValues(alpha: 0.16));
    final fg = accentColor != null
        ? Colors.white
        : (isGuest ? t.textSecondary : t.accent);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(
          color: accentColor ?? t.border,
          width: t.borderWidth > 1 ? 1.5 : 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: t.titleStyle.copyWith(
          color: fg,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class PlayerIdentityRow extends StatelessWidget {
  const PlayerIdentityRow({
    super.key,
    required this.displayName,
    this.subtitle,
    this.badgeText,
    this.markLabel,
    this.markColor,
    this.isGuest = false,
    this.trailing,
  });

  final String displayName;
  final String? subtitle;
  final String? badgeText;
  final String? markLabel;
  final Color? markColor;
  final bool isGuest;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return Row(
      children: [
        PlayerAvatar(
          name: displayName,
          accentColor: markColor,
          isGuest: isGuest,
        ),
        SizedBox(width: t.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: t.space2,
                runSpacing: t.space1,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.titleStyle,
                  ),
                  if (badgeText != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: t.space2,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: t.surfaceSubtle,
                        borderRadius: BorderRadius.circular(t.radiusPill),
                        border: Border.all(color: t.border, width: 1),
                      ),
                      child: Text(
                        badgeText!,
                        style: t.captionStyle.copyWith(color: t.textSecondary),
                      ),
                    ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.captionStyle,
                ),
              ],
            ],
          ),
        ),
        if (markLabel != null) ...[
          SizedBox(width: t.space2),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: (markColor ?? t.accent).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(t.radiusXs),
              border: Border.all(color: markColor ?? t.accent, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
              markLabel!,
              style: t.labelStyle.copyWith(
                color: markColor ?? t.accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
        if (trailing != null) ...[SizedBox(width: t.space2), trailing!],
      ],
    );
  }
}

class PlayerWaitingSlot extends StatelessWidget {
  const PlayerWaitingSlot({
    super.key,
    required this.seatLabel,
    this.playerName,
    this.isReady = false,
    this.markLabel,
    this.markColor,
  });

  final String seatLabel;
  final String? playerName;
  final bool isReady;
  final String? markLabel;
  final Color? markColor;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final occupied = playerName != null && playerName!.isNotEmpty;

    return AppSurface(
      variant: occupied ? AppSurfaceVariant.elevated : AppSurfaceVariant.subtle,
      padding: EdgeInsets.all(t.space3),
      child: occupied
          ? PlayerIdentityRow(
              displayName: playerName!,
              subtitle: isReady ? '$seatLabel • Ready' : seatLabel,
              markLabel: markLabel,
              markColor: markColor,
              trailing: Icon(
                isReady ? Icons.check_circle_rounded : Icons.schedule_rounded,
                size: 20,
                color: isReady ? t.success : t.textSecondary,
              ),
            )
          : Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: t.border, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        t.textSecondary,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: t.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Waiting for your opponent', style: t.labelStyle),
                      const SizedBox(height: 2),
                      Text(
                        'Share your code or QR to invite a player.',
                        style: t.captionStyle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class ConnectionStatusBadge extends StatelessWidget {
  const ConnectionStatusBadge({super.key, required this.status});

  final ConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final (Color dotColor, String label, IconData icon) = switch (status) {
      ConnectionStatus.connected => (
        t.success,
        'Connected',
        Icons.wifi_rounded,
      ),
      ConnectionStatus.reconnecting => (
        t.warning,
        'Reconnecting…',
        Icons.sync_rounded,
      ),
      ConnectionStatus.offline => (t.danger, 'Offline', Icons.wifi_off_rounded),
    };

    return Semantics(
      label: 'Connection status: $label',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: t.space3,
          vertical: t.space1 + 2,
        ),
        decoration: BoxDecoration(
          color: dotColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(t.radiusPill),
          border: Border.all(color: dotColor.withValues(alpha: 0.4), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: dotColor),
            SizedBox(width: t.space1 + 2),
            Text(
              label,
              style: t.captionStyle.copyWith(
                color: dotColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
