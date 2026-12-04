import 'package:flutter/material.dart';
import '../theme/app_theme_tokens.dart';
import 'app_button.dart';
import 'app_surface.dart';

class GameTile extends StatelessWidget {
  const GameTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.playerCountLabel,
    required this.onPlay,
    this.badgeText,
  });

  final String title;
  final String subtitle;
  final String playerCountLabel;
  final VoidCallback onPlay;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return AppSurface(
      variant: AppSurfaceVariant.hero,
      padding: EdgeInsets.all(t.space5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: t.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(t.radiusSm),
                  border: Border.all(
                    color: t.accent.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.grid_3x3_rounded, color: t.accent, size: 26),
              ),
              SizedBox(width: t.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.headlineStyle),
                    const SizedBox(height: 2),
                    Text(playerCountLabel, style: t.captionStyle),
                  ],
                ),
              ),
              if (badgeText != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: t.space3,
                    vertical: t.space1,
                  ),
                  decoration: BoxDecoration(
                    color: t.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(t.radiusPill),
                  ),
                  child: Text(
                    badgeText!,
                    style: t.captionStyle.copyWith(
                      color: t.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: t.space3),
          Text(subtitle, style: t.bodyStyle.copyWith(color: t.textSecondary)),
          SizedBox(height: t.space4),
          AppButton(
            label: 'Play Tic Tac Toe',
            leadingIcon: Icons.play_arrow_rounded,
            expanded: true,
            size: AppButtonSize.lg,
            onPressed: onPlay,
          ),
        ],
      ),
    );
  }
}

class RoomCodePanel extends StatelessWidget {
  const RoomCodePanel({
    super.key,
    required this.code,
    this.onCopy,
    this.onShare,
  });

  final String code;
  final VoidCallback? onCopy;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return AppSurface(
      variant: AppSurfaceVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('ROOM CODE', style: t.captionStyle.copyWith(letterSpacing: 1.4)),
          SizedBox(height: t.space2),
          SelectableText(
            code,
            style: t.displayStyle.copyWith(
              letterSpacing: 6,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          SizedBox(height: t.space4),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Copy code',
                  variant: AppButtonVariant.secondary,
                  leadingIcon: Icons.copy_rounded,
                  onPressed: onCopy,
                ),
              ),
              SizedBox(width: t.space3),
              Expanded(
                child: AppButton(
                  label: 'Share invite',
                  variant: AppButtonVariant.primary,
                  leadingIcon: Icons.share_rounded,
                  onPressed: onShare,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class QrPanel extends StatelessWidget {
  const QrPanel({super.key, required this.inviteUri, this.qrWidget});

  final String inviteUri;
  final Widget? qrWidget;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return AppSurface(
      variant: AppSurfaceVariant.standard,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 176,
            height: 176,
            padding: EdgeInsets.all(t.space3),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(t.radiusSm),
              border: Border.all(color: t.border, width: 1.5),
            ),
            alignment: Alignment.center,
            child:
                qrWidget ??
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.qr_code_2_rounded,
                      size: 96,
                      color: Color(0xFF141619),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'QR Ready',
                      style: t.captionStyle.copyWith(
                        color: const Color(0xFF5A606D),
                      ),
                    ),
                  ],
                ),
          ),
          SizedBox(height: t.space3),
          Text(
            'Have your friend scan this QR code to join right away.',
            textAlign: TextAlign.center,
            style: t.captionStyle,
          ),
        ],
      ),
    );
  }
}
