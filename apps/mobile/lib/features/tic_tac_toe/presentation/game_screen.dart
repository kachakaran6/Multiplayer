import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../rooms/presentation/room_controller.dart';
import '../domain/game_models.dart';
import 'game_controller.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, required this.roomCode});

  final String roomCode;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(gameControllerProvider.notifier).enterRoom(widget.roomCode);
    });
  }

  Future<void> _confirmLeave() async {
    final game = ref.read(gameControllerProvider);
    final active = game.match != null && !game.match!.isCompleted;
    if (active) {
      final confirmed = await showAppDialog<bool>(
        context: context,
        title: 'Leave active match?',
        message: 'Your opponent will be notified that you left this room.',
        confirmLabel: 'Leave',
        cancelLabel: 'Stay',
        isDestructive: true,
      );
      if (confirmed != true) return;
    }

    await ref.read(gameControllerProvider.notifier).leaveRoom();
    if (mounted) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final game = ref.watch(gameControllerProvider);
    final myIdentity = ref.watch(authControllerProvider).identity;
    final hapticsOn = ref.watch(themeSettingsProvider).hapticsEnabled;

    ref.listen<GameFlowState>(gameControllerProvider, (prev, next) {
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        if (hapticsOn) HapticFeedback.vibrate();
        AppToast.show(context, message: next.errorMessage!, isError: true);
        ref.read(gameControllerProvider.notifier).clearError();
      }
      if (prev?.match?.isCompleted != true &&
          next.match?.isCompleted == true &&
          hapticsOn) {
        HapticFeedback.mediumImpact();
      }
    });

    final match = game.match;
    final myMark = match?.seatForActor(myIdentity.id) ?? BoardMark.none;

    return PopScope(
      canPop: match == null || match.isCompleted,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmLeave();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Leave match',
            icon: const Icon(Icons.close_rounded),
            onPressed: _confirmLeave,
          ),
          title: Text('Room ${widget.roomCode}'),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: t.space3),
              child: Center(
                child: ConnectionStatusBadge(status: game.connectionStatus),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: game.isLoading && match == null
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(t.space4),
                    child: const AppStatePanel(
                      kind: AppFeedbackKind.loading,
                      title: 'Connecting to match…',
                      message: 'Syncing canonical board state.',
                    ),
                  ),
                )
              : match == null
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(t.space4),
                    child: AppStatePanel(
                      kind: AppFeedbackKind.error,
                      title: 'Could not load match',
                      message:
                          game.errorMessage ??
                          "Couldn't reconnect yet. Check your internet and try again.",
                      actionLabel: 'Retry',
                      onAction: () => ref
                          .read(gameControllerProvider.notifier)
                          .enterRoom(widget.roomCode),
                    ),
                  ),
                )
              : _buildMatchBody(
                  context,
                  ref,
                  t,
                  game,
                  match,
                  myIdentity.id,
                  myMark,
                  hapticsOn,
                ),
        ),
      ),
    );
  }

  Widget _buildMatchBody(
    BuildContext context,
    WidgetRef ref,
    AppThemeTokens t,
    GameFlowState game,
    TicTacToeMatch match,
    String myId,
    BoardMark myMark,
    bool hapticsOn,
  ) {
    final playerX = match.playerForSeat('X');
    final playerO = match.playerForSeat('O');
    final activePlayer = match.nextTurn == BoardMark.x ? playerX : playerO;
    final isMyTurn = !match.isCompleted && myMark == match.nextTurn;

    final bool didIWin =
        (match.outcome == MatchOutcome.xWin && myMark == BoardMark.x) ||
        (match.outcome == MatchOutcome.oWin && myMark == BoardMark.o);
    final bool isDraw = match.outcome == MatchOutcome.draw;

    return ListView(
      padding: EdgeInsets.all(t.space4),
      children: [
        if (game.opponentDisconnected && !match.isCompleted) ...[
          AppSurface(
            variant: AppSurfaceVariant.subtle,
            borderColor: t.warning,
            padding: EdgeInsets.all(t.space3),
            child: Row(
              children: [
                Icon(Icons.sync_rounded, color: t.warning, size: 18),
                SizedBox(width: t.space2),
                Expanded(
                  child: Text(
                    'Opponent connection interrupted. Waiting for them to reconnect…',
                    style: t.captionStyle.copyWith(color: t.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: t.space3),
        ],
        AppSurface(
          padding: EdgeInsets.all(t.space3),
          child: Column(
            children: [
              PlayerIdentityRow(
                displayName: playerX?.displayName ?? 'Player X',
                subtitle: playerX?.actorId == myId ? 'You' : 'Opponent',
                markLabel: 'X',
                markColor: t.playerX,
                isGuest: playerX?.isGuest ?? true,
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: t.space2),
                child: const Divider(),
              ),
              PlayerIdentityRow(
                displayName: playerO?.displayName ?? 'Player O',
                subtitle: playerO?.actorId == myId ? 'You' : 'Opponent',
                markLabel: 'O',
                markColor: t.playerO,
                isGuest: playerO?.isGuest ?? true,
              ),
            ],
          ),
        ),
        SizedBox(height: t.space3),
        if (match.isCompleted)
          ResultBanner(
            title: isDraw ? "It's a draw" : (didIWin ? 'You won' : 'You lost'),
            subtitle: 'Completed in ${match.version} moves',
            isWin: didIWin,
            isDraw: isDraw,
          )
        else
          TurnIndicator(
            activeMark: match.nextTurn,
            isMyTurn: isMyTurn,
            activePlayerName: activePlayer?.displayName ?? 'Player',
          ),
        SizedBox(height: t.space4),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: TicTacToeBoard(
              cells: match.board,
              winningLine: match.winningLine,
              pendingIndex: game.pendingCellIndex,
              interactive: isMyTurn && game.pendingCellIndex == null,
              onCellTap: (index) {
                if (hapticsOn) HapticFeedback.lightImpact();
                ref.read(gameControllerProvider.notifier).tapCell(index);
              },
            ),
          ),
        ),
        if (match.isCompleted) ...[
          SizedBox(height: t.space4),
          AppButton(
            label: game.rematchRequestedByMe
                ? 'Waiting for opponent…'
                : (game.rematchRequestedByOpponent
                      ? 'Accept rematch'
                      : 'Play again'),
            isLoading: game.rematchRequestedByMe,
            expanded: true,
            size: AppButtonSize.lg,
            onPressed: game.rematchRequestedByMe
                ? null
                : () => ref
                      .read(gameControllerProvider.notifier)
                      .requestRematch(),
          ),
          SizedBox(height: t.space3),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'New room',
                  variant: AppButtonVariant.secondary,
                  onPressed: () async {
                    await ref.read(gameControllerProvider.notifier).leaveRoom();
                    final newRoom = await ref
                        .read(roomControllerProvider.notifier)
                        .createRoom();
                    if (newRoom != null && context.mounted) {
                      context.go('${AppRoutes.roomBase}/${newRoom.code}');
                    }
                  },
                ),
              ),
              SizedBox(width: t.space3),
              Expanded(
                child: AppButton(
                  label: 'Home',
                  variant: AppButtonVariant.secondary,
                  onPressed: () async {
                    await ref.read(gameControllerProvider.notifier).leaveRoom();
                    if (context.mounted) context.go(AppRoutes.home);
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
