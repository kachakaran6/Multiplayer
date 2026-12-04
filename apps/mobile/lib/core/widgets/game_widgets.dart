import 'package:flutter/material.dart';
import '../theme/app_theme_models.dart';
import '../theme/app_theme_tokens.dart';
import 'app_surface.dart';

enum BoardMark { none, x, o }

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

    return AppSurface(
      variant: AppSurfaceVariant.subtle,
      padding: EdgeInsets.symmetric(horizontal: t.space4, vertical: t.space3),
      borderColor: isMyTurn ? markColor.withValues(alpha: 0.65) : t.border,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: markColor,
              borderRadius: BorderRadius.circular(t.radiusXs),
            ),
            alignment: Alignment.center,
            child: Text(
              markText,
              style: t.labelStyle.copyWith(
                color: Colors.white,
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
    return AspectRatio(
      aspectRatio: 1,
      child: AppSurface(
        variant: AppSurfaceVariant.elevated,
        padding: EdgeInsets.all(t.space3),
        borderRadius: t.radiusLg,
        child: GridView.builder(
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
      ),
    );
  }
}

class TicTacToeCell extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final isChunky = t.visualTheme == AppVisualTheme.chunky3d;
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final row = (index ~/ 3) + 1;
    final col = (index % 3) + 1;
    final markLabel = switch (mark) {
      BoardMark.none => 'empty',
      BoardMark.x => 'X',
      BoardMark.o => 'O',
    };

    final Color bg = isWinningCell
        ? t.win.withValues(alpha: 0.16)
        : (mark == BoardMark.none ? t.surfaceSubtle : t.surface);

    final Color borderColor = isWinningCell
        ? t.win
        : (isPending ? t.accent : t.border);

    return Semantics(
      button: interactive,
      label: 'Row $row, Column $col, $markLabel',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: interactive ? onTap : null,
          borderRadius: BorderRadius.circular(t.radiusSm),
          child: AnimatedContainer(
            duration: reducedMotion ? Duration.zero : t.fastDuration,
            curve: t.standardCurve,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(t.radiusSm),
              border: Border.all(
                color: borderColor,
                width: isWinningCell ? t.borderWidth + 1 : t.borderWidth,
              ),
              boxShadow: isChunky && mark == BoardMark.none && interactive
                  ? [
                      BoxShadow(
                        color: t.shadowSoft,
                        offset: const Offset(0, 3),
                        blurRadius: 0,
                      ),
                    ]
                  : const [],
            ),
            alignment: Alignment.center,
            child: AnimatedScale(
              scale: mark == BoardMark.none ? 0.6 : (isPending ? 0.92 : 1.0),
              duration: reducedMotion ? Duration.zero : t.normalDuration,
              curve: t.emphasizedCurve,
              child: mark == BoardMark.none
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: EdgeInsets.all(t.space4),
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _MarkPainter(
                          mark: mark,
                          color: mark == BoardMark.x ? t.playerX : t.playerO,
                          strokeWidth: isChunky ? 9 : 7,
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

class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.mark,
    required this.color,
    required this.strokeWidth,
  });

  final BoardMark mark;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (mark == BoardMark.x) {
      canvas.drawLine(Offset.zero, Offset(size.width, size.height), paint);
      canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
    } else if (mark == BoardMark.o) {
      final center = Offset(size.width / 2, size.height / 2);
      final radius = (size.shortestSide / 2) - (strokeWidth * 0.25);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) {
    return oldDelegate.mark != mark ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class ResultBanner extends StatelessWidget {
  const ResultBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isWin,
    required this.isDraw,
  });

  final String title;
  final String subtitle;
  final bool isWin;
  final bool isDraw;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final Color tone = isWin
        ? t.win
        : isDraw
        ? t.draw
        : t.danger;
    final IconData icon = isWin
        ? Icons.emoji_events_rounded
        : isDraw
        ? Icons.handshake_rounded
        : Icons.replay_rounded;

    return AppSurface(
      variant: AppSurfaceVariant.hero,
      borderColor: tone.withValues(alpha: 0.55),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(t.radiusSm),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: tone, size: 26),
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
