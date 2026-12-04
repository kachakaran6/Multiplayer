import 'package:flutter/material.dart';
import '../theme/app_theme_models.dart';
import '../theme/app_theme_tokens.dart';
import 'app_surface.dart';

enum BoardMark { none, x, o }

/// Ruled turn nameplate above the tabletop board.
class TurnIndicator extends StatelessWidget {
  const TurnIndicator({
    super.key,
    required this.activeMark,
    required this.isMyTurn,
    required this.activePlayerName,
  });

  final BoardMark activeMark;
  final bool isMyTurn;
  final String activePlayerName;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final markColor = activeMark == BoardMark.x ? t.playerX : t.playerO;
    final markText = activeMark == BoardMark.x ? 'X' : 'O';
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final Color badgeFg = markColor.computeLuminance() < 0.25
        ? Colors.white
        : const Color(0xFF141413);

    return AnimatedContainer(
      duration: reducedMotion ? Duration.zero : t.normalDuration,
      curve: t.standardCurve,
      padding: EdgeInsets.symmetric(horizontal: t.space4, vertical: t.space3),
      decoration: BoxDecoration(
        color: isMyTurn ? t.raisedSurface : t.recessedSurface,
        borderRadius: BorderRadius.circular(t.radiusSm),
        border: Border.all(
          color: isMyTurn ? markColor : t.border,
          width: isMyTurn ? t.borderWidth + 0.5 : t.borderWidth,
        ),
        boxShadow: isMyTurn
            ? [
                BoxShadow(
                  color: t.shadowAmbient,
                  offset: const Offset(0, 3),
                  blurRadius: 8,
                ),
              ]
            : const [],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: markColor,
              borderRadius: BorderRadius.circular(t.radiusXs),
              boxShadow: [
                BoxShadow(
                  color: Color.lerp(markColor, Colors.black, 0.35)!,
                  offset: const Offset(0, 2),
                  blurRadius: 0,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              markText,
              style: t.labelStyle.copyWith(
                color: badgeFg,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(width: t.space3),
          Flexible(
            child: Text(
              isMyTurn
                  ? 'Your turn ($markText)'
                  : "$activePlayerName's turn ($markText)",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.titleStyle,
            ),
          ),
        ],
      ),
    );
  }
}

/// Physical board tray with recessed cell well, sculpted X/O pieces, and an
/// inked winning-line strike overlay.
class TicTacToeBoard extends StatelessWidget {
  const TicTacToeBoard({
    super.key,
    required this.cells,
    required this.onCellTap,
    this.winningLine = const [],
    this.pendingIndex,
    this.interactive = true,
  }) : assert(cells.length == 9);

  final List<BoardMark> cells;
  final ValueChanged<int>? onCellTap;
  final List<int> winningLine;
  final int? pendingIndex;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return AspectRatio(
      aspectRatio: 1,
      child: AppSurface(
        variant: AppSurfaceVariant.hero,
        padding: EdgeInsets.all(t.space3 + 2),
        borderRadius: t.radiusLg,
        child: Container(
          padding: EdgeInsets.all(t.space2),
          decoration: BoxDecoration(
            color: t.recessedSurface,
            borderRadius: BorderRadius.circular(t.radiusMd),
            border: Border.all(color: t.borderStrong, width: t.borderWidth),
          ),
          child: Stack(
            children: [
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 9,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: t.space2,
                  mainAxisSpacing: t.space2,
                ),
                itemBuilder: (context, index) {
                  return TicTacToeCell(
                    index: index,
                    mark: cells[index],
                    isWinningCell: winningLine.contains(index),
                    isPending: pendingIndex == index,
                    interactive: interactive && cells[index] == BoardMark.none,
                    onTap: onCellTap == null ? null : () => onCellTap!(index),
                  );
                },
              ),
              if (winningLine.length == 3)
                Positioned.fill(
                  child: IgnorePointer(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: reducedMotion ? 1.0 : 0.0,
                        end: 1.0,
                      ),
                      duration: reducedMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      builder: (context, progress, _) {
                        return CustomPaint(
                          painter: _WinningLinePainter(
                            indices: winningLine,
                            spacing: t.space2,
                            color: t.win,
                            progress: progress,
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class TicTacToeCell extends StatefulWidget {
  const TicTacToeCell({
    super.key,
    required this.index,
    required this.mark,
    required this.isWinningCell,
    required this.isPending,
    required this.interactive,
    required this.onTap,
  });

  final int index;
  final BoardMark mark;
  final bool isWinningCell;
  final bool isPending;
  final bool interactive;
  final VoidCallback? onTap;

  @override
  State<TicTacToeCell> createState() => _TicTacToeCellState();
}

class _TicTacToeCellState extends State<TicTacToeCell> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final isSoftClay = t.visualTheme == AppVisualTheme.softClay;
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final row = (widget.index ~/ 3) + 1;
    final col = (widget.index % 3) + 1;
    final markLabel = switch (widget.mark) {
      BoardMark.none => 'empty',
      BoardMark.x => 'X',
      BoardMark.o => 'O',
    };

    final bool isEmpty = widget.mark == BoardMark.none;
    final bool canTap = widget.interactive && widget.onTap != null;
    final bool isDepressed = _pressed && canTap;

    final Color bg = widget.isWinningCell
        ? t.win.withValues(alpha: 0.14)
        : (isEmpty
              ? (canTap && _hovered
                    ? Color.lerp(t.paperSurface, t.accent, 0.05)!
                    : t.paperSurface)
              : t.raisedSurface);

    final Color borderColor = widget.isWinningCell
        ? t.win
        : (widget.isPending ? t.accent : (canTap ? t.borderStrong : t.border));

    final List<BoxShadow> tileShadow = widget.isWinningCell
        ? const []
        : canTap
        ? [
            BoxShadow(
              color: Color.lerp(t.borderStrong, t.shadowKey, 0.38)!,
              offset: Offset(0, isDepressed ? 0.5 : (isSoftClay ? 3.0 : 2.0)),
              blurRadius: 0,
            ),
          ]
        : [
            BoxShadow(
              color: t.shadowAmbient.withValues(alpha: 0.5),
              offset: const Offset(0, 1),
              blurRadius: 2,
            ),
          ];

    return Semantics(
      button: widget.interactive,
      enabled: canTap,
      label: 'Row $row, Column $col, $markLabel',
      child: MouseRegion(
        cursor: canTap ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTapDown: canTap ? (_) => setState(() => _pressed = true) : null,
          onTapUp: canTap ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: canTap ? () => setState(() => _pressed = false) : null,
          onTap: canTap ? widget.onTap : null,
          child: AnimatedContainer(
            duration: reducedMotion ? Duration.zero : t.fastDuration,
            curve: t.standardCurve,
            transform: Matrix4.translationValues(
              0,
              isDepressed ? (isSoftClay ? 2.5 : 1.5) : 0,
              0,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(t.radiusSm),
              border: Border.all(
                color: borderColor,
                width: widget.isWinningCell
                    ? t.borderWidth + 0.8
                    : t.borderWidth,
              ),
              boxShadow: tileShadow,
            ),
            alignment: Alignment.center,
            child: AnimatedScale(
              scale: isEmpty ? 0.55 : (widget.isPending ? 0.90 : 1.0),
              duration: reducedMotion ? Duration.zero : t.normalDuration,
              curve: t.emphasizedCurve,
              child: isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: EdgeInsets.all(t.space4),
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _SculptedMarkPainter(
                          mark: widget.mark,
                          color: widget.mark == BoardMark.x
                              ? t.playerX
                              : t.playerO,
                          shadowColor: t.shadowKey,
                          strokeWidth: isSoftClay ? 8.5 : 7.0,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SculptedMarkPainter extends CustomPainter {
  const _SculptedMarkPainter({
    required this.mark,
    required this.color,
    required this.shadowColor,
    required this.strokeWidth,
  });

  final BoardMark mark;
  final Color color;
  final Color shadowColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()
      ..color = shadowColor.withValues(alpha: 0.25)
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final bodyPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = strokeWidth * 0.24
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (mark == BoardMark.x) {
      const drop = Offset(0, 1.5);
      canvas.drawLine(
        Offset.zero + drop,
        Offset(size.width, size.height) + drop,
        shadowPaint,
      );
      canvas.drawLine(
        Offset(size.width, 0) + drop,
        Offset(0, size.height) + drop,
        shadowPaint,
      );

      canvas.drawLine(Offset.zero, Offset(size.width, size.height), bodyPaint);
      canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), bodyPaint);

      canvas.drawLine(
        const Offset(1, 0),
        Offset(size.width * 0.38, size.height * 0.38),
        highlightPaint,
      );
    } else if (mark == BoardMark.o) {
      final center = Offset(size.width / 2, size.height / 2);
      final radius = (size.shortestSide / 2) - (strokeWidth * 0.25);
      canvas.drawCircle(center + const Offset(0, 1.5), radius, shadowPaint);
      canvas.drawCircle(center, radius, bodyPaint);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth * 0.14),
        -2.4,
        1.4,
        false,
        highlightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SculptedMarkPainter oldDelegate) {
    return oldDelegate.mark != mark ||
        oldDelegate.color != color ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class _WinningLinePainter extends CustomPainter {
  const _WinningLinePainter({
    required this.indices,
    required this.spacing,
    required this.color,
    required this.progress,
  });

  final List<int> indices;
  final double spacing;
  final Color color;
  final double progress;

  Offset _cellCenter(int index, Size size) {
    final row = index ~/ 3;
    final col = index % 3;
    final cellW = (size.width - spacing * 2) / 3;
    final cellH = (size.height - spacing * 2) / 3;
    final cx = col * (cellW + spacing) + cellW / 2;
    final cy = row * (cellH + spacing) + cellH / 2;
    return Offset(cx, cy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (indices.length < 2) return;
    final start = _cellCenter(indices.first, size);
    final end = _cellCenter(indices.last, size);
    final currentEnd = Offset.lerp(start, end, progress) ?? end;

    final strikePaint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(start, currentEnd, strikePaint);
  }

  @override
  bool shouldRepaint(covariant _WinningLinePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.indices != indices ||
      oldDelegate.color != color;
}

class ResultBanner extends StatelessWidget {
  const ResultBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isWin,
    required this.isDraw,
    this.isCancelled = false,
  });

  final String title;
  final String subtitle;
  final bool isWin;
  final bool isDraw;
  final bool isCancelled;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final Color tone = isCancelled
        ? t.warning
        : isWin
        ? t.win
        : isDraw
        ? t.draw
        : t.danger;
    final IconData icon = isCancelled
        ? Icons.cancel_outlined
        : isWin
        ? Icons.workspace_premium_outlined
        : isDraw
        ? Icons.handshake_outlined
        : Icons.replay_rounded;

    return AppSurface(
      variant: AppSurfaceVariant.hero,
      borderColor: tone,
      padding: EdgeInsets.all(t.space4),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: t.recessedSurface,
              borderRadius: BorderRadius.circular(t.radiusSm),
              border: Border.all(color: tone, width: t.borderWidth),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: tone, size: 24),
          ),
          SizedBox(width: t.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.headlineStyle),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: t.bodyStyle.copyWith(color: t.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
