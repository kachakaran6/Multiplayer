import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/audio/feedback_service.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/paper_material.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../results/presentation/match_result_panel.dart';
import '../../rooms/domain/room_models.dart';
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
    final themeSettings = ref.watch(themeSettingsProvider);

    ref.listen<GameFlowState>(gameControllerProvider, (prev, next) {
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        FeedbackService.rejectMove(haptics: themeSettings.hapticsEnabled);
        AppToast.show(context, message: next.errorMessage!, isError: true);
        ref.read(gameControllerProvider.notifier).clearError();
      }
      if (prev?.match?.isCompleted != true && next.match?.isCompleted == true) {
        FeedbackService.matchComplete(
          haptics: themeSettings.hapticsEnabled,
          sound: themeSettings.soundEnabled,
        );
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
        body: PaperGrainOverlay(
          child: SafeArea(
            child: game.isLoading && match == null
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(t.space4),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: const AppStatePanel(
                          kind: AppFeedbackKind.loading,
                          title: 'Connecting to match…',
                          message: 'Syncing canonical board state.',
                        ),
                      ),
                    ),
                  )
                : match == null
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(t.space4),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: AppStatePanel(
                          kind: AppFeedbackKind.offline,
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
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: _buildMatchBody(
                        context,
                        ref,
                        t,
                        game,
                        match,
                        myIdentity.id,
                        myIdentity.isGuest,
                        myMark,
                        themeSettings.hapticsEnabled,
                        themeSettings.soundEnabled,
                      ),
                    ),
                  ),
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
    bool isGuest,
    BoardMark myMark,
    bool hapticsOn,
    bool soundOn,
  ) {
    final playerX = match.playerForSeat('X');
    final playerO = match.playerForSeat('O');
    final activePlayer = match.nextTurn == BoardMark.x ? playerX : playerO;
    final bool matchCancelled = game.room?.status == RoomStatus.cancelled;
    final bool isFinished = match.isCompleted || matchCancelled;
    final isMyTurn = !isFinished && myMark == match.nextTurn;

    return ListView(
      padding: EdgeInsets.all(t.space4),
      children: [
        if (game.connectionStatus != ConnectionStatus.connected) ...[
          AppSurface(
            variant: AppSurfaceVariant.recessed,
            borderColor: game.connectionStatus == ConnectionStatus.offline
                ? t.danger
                : t.warning,
            padding: EdgeInsets.all(t.space3),
            child: Row(
              children: [
                Icon(
                  game.connectionStatus == ConnectionStatus.offline
                      ? Icons.wifi_off_rounded
                      : Icons.sync_rounded,
                  color: game.connectionStatus == ConnectionStatus.offline
                      ? t.danger
                      : t.warning,
                  size: 18,
                ),
                SizedBox(width: t.space2),
                Expanded(
                  child: Text(
                    game.connectionStatus == ConnectionStatus.offline
                        ? "Couldn't reconnect yet. Check your internet and try again."
                        : 'Connection interrupted. Reconnecting…',
                    style: t.captionStyle.copyWith(color: t.textPrimary),
                  ),
                ),
                if (game.connectionStatus == ConnectionStatus.offline) ...[
                  SizedBox(width: t.space2),
                  AppButton(
                    label: 'Retry',
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.sm,
                    onPressed: () => ref
                        .read(gameControllerProvider.notifier)
                        .enterRoom(widget.roomCode),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: t.space3),
        ],
        if (game.opponentDisconnected && !isFinished) ...[
          AppSurface(
            variant: AppSurfaceVariant.recessed,
            borderColor: t.warning,
            padding: EdgeInsets.all(t.space3),
            child: Row(
              children: [
                Icon(Icons.link_off_rounded, color: t.warning, size: 18),
                SizedBox(width: t.space2),
                Expanded(
                  child: Text(
                    'Opponent disconnected. Waiting for them to rejoin…',
                    style: t.captionStyle.copyWith(color: t.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: t.space3),
        ],
        Column(
          children: [
            PlayerIdentityRow(
              displayName: playerX?.displayName ?? 'Player X',
              subtitle: playerX?.actorId == myId ? 'You' : 'Opponent',
              markLabel: 'X',
              markColor: t.playerX,
              isGuest: playerX?.isGuest ?? true,
            ),
            const EditorialRule(spacing: 8),
            PlayerIdentityRow(
              displayName: playerO?.displayName ?? 'Player O',
              subtitle: playerO?.actorId == myId ? 'You' : 'Opponent',
              markLabel: 'O',
              markColor: t.playerO,
              isGuest: playerO?.isGuest ?? true,
            ),
          ],
        ),
        SizedBox(height: t.space3),
        if (isFinished)
          MatchResultPanel(
            match: match,
            myMark: myMark,
            isGuest: isGuest,
            rematchRequestedByMe: game.rematchRequestedByMe,
            rematchRequestedByOpponent: game.rematchRequestedByOpponent,
            opponentDisconnected: game.opponentDisconnected,
            matchCancelled: matchCancelled,
            onRematch: () =>
                ref.read(gameControllerProvider.notifier).requestRematch(),
            onNewRoom: () async {
              await ref.read(gameControllerProvider.notifier).leaveRoom();
              final newRoom = await ref
                  .read(roomControllerProvider.notifier)
                  .createRoom();
              if (newRoom != null && context.mounted) {
                context.go('${AppRoutes.roomBase}/${newRoom.code}');
              }
            },
            onHome: () async {
              await ref.read(gameControllerProvider.notifier).leaveRoom();
              if (context.mounted) context.go(AppRoutes.home);
            },
            onCreateAccount: () => context.push(AppRoutes.signIn),
            onViewStats: () async {
              await ref.read(gameControllerProvider.notifier).leaveRoom();
              if (context.mounted) context.go(AppRoutes.profile);
            },
          )
        else
          Semantics(
            liveRegion: true,
            child: TurnIndicator(
              activeMark: match.nextTurn,
              isMyTurn: isMyTurn,
              activePlayerName: activePlayer?.displayName ?? 'Player',
            ),
          ),
        SizedBox(height: t.space4),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: TicTacToeBoard(
              cells: match.board,
              winningLine: match.winningLine,
              pendingIndex: game.pendingCellIndex,
              interactive: isMyTurn && game.pendingCellIndex == null,
              onCellTap: (index) {
                FeedbackService.tapMove(haptics: hapticsOn, sound: soundOn);
                ref.read(gameControllerProvider.notifier).tapCell(index);
              },
            ),
          ),
        ),
      ],
    );
  }
}
