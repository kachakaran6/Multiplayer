import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/app/app.dart';
import 'package:playroom/app/router/app_router.dart';
import 'package:playroom/core/realtime/realtime_game_client.dart';
import 'package:playroom/core/storage/secure_token_storage.dart';
import 'package:playroom/core/theme/theme_controller.dart';
import 'package:playroom/core/widgets/game_widgets.dart';
import 'package:playroom/core/widgets/player_widgets.dart';
import 'package:playroom/features/auth/presentation/auth_controller.dart';
import 'package:playroom/features/rooms/domain/room_models.dart';
import 'package:playroom/features/tic_tac_toe/domain/game_models.dart';
import 'package:playroom/features/tic_tac_toe/presentation/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart';

class FakeRealtimeGameClient implements RealtimeGameClient {
  final _connCtrl = StreamController<ConnectionStatus>.broadcast();
  final _roomCtrl = StreamController<RoomState>.broadcast();
  final _matchCtrl = StreamController<TicTacToeMatch>.broadcast();
  final _rejectCtrl = StreamController<MoveRejection>.broadcast();
  final _rematchCtrl = StreamController<String>.broadcast();
  final _leftCtrl = StreamController<String>.broadcast();

  TicTacToeMatch currentMatch = TicTacToeMatch(
    matchId: 'match-1',
    roomId: 'room-1',
    gameKey: 'tic-tac-toe',
    rulesVersion: 1,
    isRanked: false,
    players: const [
      RoomPlayer(
        seat: 'X',
        actorId: 'guest-1',
        actorType: 'guest',
        displayName: 'Guest 1001',
      ),
      RoomPlayer(
        seat: 'O',
        actorId: 'guest-2',
        actorType: 'guest',
        displayName: 'Friend',
      ),
    ],
    board: List.filled(9, BoardMark.none),
    nextTurn: BoardMark.x,
    version: 0,
    isCompleted: false,
    outcome: MatchOutcome.none,
    winningLine: const [],
  );

  bool rejectMoves = false;

  @override
  Stream<ConnectionStatus> get connectionStatusStream => _connCtrl.stream;
  @override
  Stream<RoomState> get roomStateStream => _roomCtrl.stream;
  @override
  Stream<TicTacToeMatch> get matchStateStream => _matchCtrl.stream;
  @override
  Stream<MoveRejection> get moveRejectedStream => _rejectCtrl.stream;
  @override
  Stream<String> get rematchRequestedStream => _rematchCtrl.stream;
  @override
  Stream<String> get playerLeftStream => _leftCtrl.stream;

  @override
  Future<void> connect(String accessToken) async {
    _connCtrl.add(ConnectionStatus.connected);
  }

  @override
  Future<({bool ok, String? error, RoomState? room, TicTacToeMatch? match})>
  joinRoom(String roomCode) async {
    return (ok: true, error: null, room: null, match: currentMatch);
  }

  @override
  Future<({bool ok, String? error, TicTacToeMatch? match})> submitMove({
    required String matchId,
    required int cellIndex,
    required int expectedMoveNumber,
    required String idempotencyKey,
  }) async {
    if (rejectMoves) {
      return (ok: false, error: 'Wait for your turn.', match: currentMatch);
    }
    final nextBoard = List<BoardMark>.from(currentMatch.board);
    nextBoard[cellIndex] = currentMatch.nextTurn;
    final win =
        nextBoard[0] == BoardMark.x &&
        nextBoard[1] == BoardMark.x &&
        nextBoard[2] == BoardMark.x;

    currentMatch = TicTacToeMatch(
      matchId: currentMatch.matchId,
      roomId: currentMatch.roomId,
      gameKey: 'tic-tac-toe',
      rulesVersion: 1,
      isRanked: false,
      players: currentMatch.players,
      board: nextBoard,
      nextTurn: currentMatch.nextTurn == BoardMark.x
          ? BoardMark.o
          : BoardMark.x,
      version: currentMatch.version + 1,
      isCompleted: win,
      outcome: win ? MatchOutcome.xWin : MatchOutcome.none,
      winningLine: win ? const [0, 1, 2] : const [],
    );
    _matchCtrl.add(currentMatch);
    return (ok: true, error: null, match: currentMatch);
  }

  @override
  Future<({bool ok, bool rematchStarted, String? error, TicTacToeMatch? match})>
  requestRematch(String matchId) async {
    currentMatch = TicTacToeMatch(
      matchId: 'match-2',
      roomId: 'room-1',
      gameKey: 'tic-tac-toe',
      rulesVersion: 1,
      isRanked: false,
      players: currentMatch.players,
      board: List.filled(9, BoardMark.none),
      nextTurn: BoardMark.x,
      version: 0,
      isCompleted: false,
      outcome: MatchOutcome.none,
      winningLine: const [],
    );
    return (ok: true, rematchStarted: true, error: null, match: currentMatch);
  }

  @override
  Future<void> leaveRoom(String roomId) async {}

  @override
  void disconnect() {
    _connCtrl.close();
    _roomCtrl.close();
    _matchCtrl.close();
    _rejectCtrl.close();
    _rematchCtrl.close();
    _leftCtrl.close();
  }
}

void main() {
  testWidgets(
    'Gameplay screen handles moves, win banner, rematch, and leave confirmation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeSocket = FakeRealtimeGameClient();
      final router = createAppRouter(
        initialLocation: '${AppRoutes.gameBase}/K7M2P9',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            realtimeGameClientProvider.overrideWithValue(fakeSocket),
          ],
          child: PlayroomApp(router: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your turn (X)'), findsOneWidget);

      // Play X at cell 0
      await tester.tap(find.bySemanticsLabel('Row 1, Column 1, empty'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Row 1, Column 1, X'), findsOneWidget);
      expect(find.text("Friend's turn (O)"), findsOneWidget);

      // Opponent plays cell 3 and 4, X plays 1 and 2 to win
      await fakeSocket.submitMove(
        matchId: 'match-1',
        cellIndex: 3,
        expectedMoveNumber: 1,
        idempotencyKey: 'o1',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Row 1, Column 2, empty'));
      await tester.pumpAndSettle();
      await fakeSocket.submitMove(
        matchId: 'match-1',
        cellIndex: 4,
        expectedMoveNumber: 3,
        idempotencyKey: 'o2',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Row 1, Column 3, empty'));
      await tester.pumpAndSettle();

      expect(find.text('You won'), findsOneWidget);

      // Rematch starts fresh match
      await tester.scrollUntilVisible(
        find.text('Play again'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Play again'), findsOneWidget);
      await tester.tap(find.text('Play again'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Your turn (X)'),
        -200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Your turn (X)'), findsOneWidget);

      // Leave active match asks for confirmation
      await tester.tap(find.byTooltip('Leave match'));
      await tester.pumpAndSettle();
      expect(find.text('Leave active match?'), findsOneWidget);
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();
      expect(find.text('Play Tic Tac Toe'), findsOneWidget);
    },
  );
}
