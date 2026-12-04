import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../tic_tac_toe/domain/game_models.dart';

class MatchResultPanel extends StatelessWidget {
  const MatchResultPanel({
    super.key,
    required this.match,
    required this.myMark,
    required this.isGuest,
    required this.rematchRequestedByMe,
    required this.rematchRequestedByOpponent,
    required this.onRematch,
    required this.onNewRoom,
    required this.onHome,
    this.onCreateAccount,
    this.onViewStats,
    this.opponentDisconnected = false,
    this.matchCancelled = false,
  });

  final TicTacToeMatch match;
  final BoardMark myMark;
  final bool isGuest;
  final bool rematchRequestedByMe;
  final bool rematchRequestedByOpponent;
  final VoidCallback onRematch;
  final VoidCallback onNewRoom;
  final VoidCallback onHome;
  final VoidCallback? onCreateAccount;
  final VoidCallback? onViewStats;
  final bool opponentDisconnected;
  final bool matchCancelled;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final bool didIWin =
        (match.outcome == MatchOutcome.xWin && myMark == BoardMark.x) ||
        (match.outcome == MatchOutcome.oWin && myMark == BoardMark.o);
    final bool isDraw = match.outcome == MatchOutcome.draw;

    final String title = matchCancelled
        ? 'Match cancelled'
        : opponentDisconnected && match.outcome == MatchOutcome.none
        ? 'Opponent disconnected'
        : isDraw
        ? "It's a draw"
        : (didIWin ? 'You won' : 'You lost');
    final String modeLabel = match.isRanked ? 'Ranked match' : 'Casual match';
    final String subtitle = matchCancelled
        ? 'This match was cancelled before completion.'
        : '$modeLabel • ${match.version} moves';

    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultBanner(
            title: title,
            subtitle: subtitle,
            isWin: didIWin && !matchCancelled,
            isDraw: isDraw && !matchCancelled,
            isCancelled: matchCancelled,
          ),
          SizedBox(height: t.space3),
          if (!matchCancelled) ...[
            AppButton(
              label: rematchRequestedByMe
                  ? 'Waiting for opponent…'
                  : (rematchRequestedByOpponent
                        ? 'Accept rematch'
                        : 'Play again'),
              variant: AppButtonVariant.gameAction,
              leadingIcon: rematchRequestedByMe ? null : Icons.replay_rounded,
              isLoading: rematchRequestedByMe,
              expanded: true,
              size: AppButtonSize.lg,
              onPressed: rematchRequestedByMe ? null : onRematch,
            ),
            SizedBox(height: t.space3),
          ],
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'New room',
                  variant: AppButtonVariant.secondary,
                  onPressed: onNewRoom,
                ),
              ),
              SizedBox(width: t.space3),
              Expanded(
                child: AppButton(
                  label: 'Home',
                  variant: AppButtonVariant.outline,
                  onPressed: onHome,
                ),
              ),
            ],
          ),
          if (!isGuest && onViewStats != null) ...[
            SizedBox(height: t.space3),
            AppButton(
              label: 'View stats & history',
              variant: AppButtonVariant.tertiary,
              leadingIcon: Icons.bar_chart_rounded,
              onPressed: onViewStats,
            ),
          ],
          if (isGuest && onCreateAccount != null) ...[
            SizedBox(height: t.space4),
            AppSurface(
              variant: AppSurfaceVariant.paper,
              padding: EdgeInsets.all(t.space3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        color: t.accent,
                        size: 20,
                      ),
                      SizedBox(width: t.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Keep your stats and match history',
                              style: t.labelStyle,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Verify an email in seconds to appear on leaderboards.',
                              style: t.captionStyle,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: t.space3),
                  AppButton(
                    label: 'Create free account',
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.sm,
                    expanded: true,
                    onPressed: onCreateAccount,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
