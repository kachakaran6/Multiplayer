import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../theme/app_theme_tokens.dart';
import 'app_button.dart';
import 'app_surface.dart';

/// Miniature carved Tic Tac Toe grid emblem for the focal match plaque.
class _MiniBoardEmblem extends StatelessWidget {
  const _MiniBoardEmblem({required this.t});

  final AppThemeTokens t;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: t.recessedSurface,
        borderRadius: BorderRadius.circular(t.radiusSm),
        border: Border.all(color: t.borderStrong, width: t.borderWidth),
      ),
      child: CustomPaint(
        painter: _MiniGridPainter(
          gridColor: t.borderStrong,
          xColor: t.playerX,
          oColor: t.playerO,
        ),
      ),
    );
  }
}

class _MiniGridPainter extends CustomPainter {
  const _MiniGridPainter({
    required this.gridColor,
    required this.xColor,
    required this.oColor,
  });

  final Color gridColor;
  final Color xColor;
  final Color oColor;

  @override
  void paint(Canvas canvas, Size size) {
    final thirdW = size.width / 3;
    final thirdH = size.height / 3;
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    for (var i = 1; i <= 2; i++) {
      canvas.drawLine(
        Offset(thirdW * i, 0),
        Offset(thirdW * i, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(0, thirdH * i),
        Offset(size.width, thirdH * i),
        gridPaint,
      );
    }

    final xPaint = Paint()
      ..color = xColor
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      const Offset(2.5, 2.5),
      Offset(thirdW - 2.5, thirdH - 2.5),
      xPaint,
    );
    canvas.drawLine(
      Offset(thirdW - 2.5, 2.5),
      Offset(2.5, thirdH - 2.5),
      xPaint,
    );

    final oPaint = Paint()
      ..color = oColor
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      thirdW * 0.28,
      oPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniGridPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor ||
      oldDelegate.xColor != xColor ||
      oldDelegate.oColor != oColor;
}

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MiniBoardEmblem(t: t),
              SizedBox(width: t.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.headlineStyle),
                    const SizedBox(height: 2),
                    Text(
                      playerCountLabel,
                      style: t.captionStyle.copyWith(color: t.textSecondary),
                    ),
                  ],
                ),
              ),
              if (badgeText != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: t.space2 + 2,
                    vertical: t.space1,
                  ),
                  decoration: BoxDecoration(
                    color: t.recessedSurface,
                    borderRadius: BorderRadius.circular(t.radiusXs),
                    border: Border.all(color: t.borderStrong, width: 1),
                  ),
                  child: Text(
                    badgeText!,
                    style: t.captionStyle.copyWith(
                      color: t.accent,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: t.space4),
          Text(
            subtitle,
            style: t.bodyStyle.copyWith(color: t.textSecondary, height: 1.45),
          ),
          SizedBox(height: t.space4),
          AppButton(
            label: 'Play Tic Tac Toe',
            variant: AppButtonVariant.gameAction,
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

/// Physical table-pass room invitation panel with monospaced numeric code
/// typography, immediate copy confirmation feedback, and native share action.
class RoomCodePanel extends StatefulWidget {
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
  State<RoomCodePanel> createState() => _RoomCodePanelState();
}

class _RoomCodePanelState extends State<RoomCodePanel> {
  bool _justCopied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  void _handleCopy() {
    widget.onCopy?.call();
    _resetTimer?.cancel();
    setState(() => _justCopied = true);
    _resetTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() => _justCopied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return AppSurface(
      variant: AppSurfaceVariant.hero,
      padding: EdgeInsets.all(t.space5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'TABLE INVITATION CODE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.captionStyle.copyWith(
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                    color: t.textSecondary,
                  ),
                ),
              ),
              Text(
                'ROOM PASS',
                style: t.captionStyle.copyWith(
                  letterSpacing: 1.0,
                  fontSize: 10.5,
                  color: t.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: t.space3),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: t.space3,
              vertical: t.space4,
            ),
            decoration: BoxDecoration(
              color: t.recessedSurface,
              borderRadius: BorderRadius.circular(t.radiusSm),
              border: Border.all(color: t.borderStrong, width: t.borderWidth),
            ),
            alignment: Alignment.center,
            child: SelectionArea(
              child: Text(
                widget.code,
                textAlign: TextAlign.center,
                style: t.codeDisplayStyle.copyWith(color: t.textPrimary),
              ),
            ),
          ),
          SizedBox(height: t.space4),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: _justCopied ? 'Copied!' : 'Copy code',
                  variant: AppButtonVariant.secondary,
                  leadingIcon: _justCopied
                      ? Icons.check_rounded
                      : Icons.copy_rounded,
                  onPressed: widget.onCopy == null ? null : _handleCopy,
                ),
              ),
              SizedBox(width: t.space3),
              Expanded(
                child: AppButton(
                  label: 'Share invite',
                  variant: AppButtonVariant.primary,
                  leadingIcon: Icons.share_rounded,
                  onPressed: widget.onShare,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Framed high-contrast quiet-zone QR code card for scanning table invites.
class QrPanel extends StatelessWidget {
  const QrPanel({super.key, required this.inviteUri, this.qrWidget});

  final String inviteUri;
  final Widget? qrWidget;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return AppSurface(
      variant: AppSurfaceVariant.paper,
      padding: EdgeInsets.all(t.space4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'SCAN TO JOIN',
            style: t.captionStyle.copyWith(
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
              color: t.textSecondary,
            ),
          ),
          SizedBox(height: t.space3),
          Container(
            padding: EdgeInsets.all(t.space3 + 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(t.radiusSm),
              border: Border.all(color: t.borderStrong, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: t.shadowAmbient,
                  offset: const Offset(0, 3),
                  blurRadius: 8,
                ),
              ],
            ),
            child:
                qrWidget ??
                QrImageView(
                  data: inviteUri,
                  version: QrVersions.auto,
                  size: 148,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xFF141413),
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Color(0xFF141413),
                  ),
                ),
          ),
          SizedBox(height: t.space3),
          Text(
            'Have your friend point their camera at this pass to enter the table.',
            textAlign: TextAlign.center,
            style: t.captionStyle.copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }
}
