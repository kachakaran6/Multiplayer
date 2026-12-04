import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/app/app.dart';
import 'package:playroom/app/router/app_router.dart';
import 'package:playroom/core/storage/secure_token_storage.dart';
import 'package:playroom/core/theme/app_theme_builder.dart';
import 'package:playroom/core/theme/app_theme_models.dart';
import 'package:playroom/core/theme/theme_controller.dart';
import 'package:playroom/core/widgets/game_widgets.dart';
import 'package:playroom/features/auth/presentation/auth_controller.dart';
import 'package:playroom/features/results/presentation/match_result_panel.dart';
import 'package:playroom/features/rooms/domain/room_models.dart';
import 'package:playroom/features/tic_tac_toe/domain/game_models.dart';
import 'package:playroom/features/tic_tac_toe/presentation/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart';
import 'tic_tac_toe_test.dart';

void main() {
  testWidgets(
    'Draw result shows non-blocking guest account prompt without interrupting play',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeSocket = FakeRealtimeGameClient();
      fakeSocket.currentMatch = const TicTacToeMatch(
        matchId: 'match-draw',
        roomId: 'room-1',
        gameKey: 'tic-tac-toe',
        rulesVersion: 1,
        isRanked: false,
        players: [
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
        board: [
          BoardMark.x,
          BoardMark.o,
          BoardMark.x,
          BoardMark.x,
          BoardMark.o,
          BoardMark.o,
          BoardMark.o,
          BoardMark.x,
          BoardMark.x,
        ],
        nextTurn: BoardMark.o,
        version: 9,
        isCompleted: true,
        outcome: MatchOutcome.draw,
        winningLine: [],
      );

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

      expect(find.text("It's a draw"), findsOneWidget);
      expect(find.text('Casual match • 9 moves'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Create free account'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Keep your stats and match history'), findsOneWidget);
      expect(find.text('Create free account'), findsOneWidget);
    },
  );

  testWidgets(
    'Loss result renders properly and triggers sign-in flow only when guest taps CTA',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeSocket = FakeRealtimeGameClient();
      fakeSocket.currentMatch = const TicTacToeMatch(
        matchId: 'match-loss',
        roomId: 'room-1',
        gameKey: 'tic-tac-toe',
        rulesVersion: 1,
        isRanked: false,
        players: [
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
        board: [
          BoardMark.x,
          BoardMark.x,
          BoardMark.none,
          BoardMark.o,
          BoardMark.o,
          BoardMark.o,
          BoardMark.x,
          BoardMark.none,
          BoardMark.none,
        ],
        nextTurn: BoardMark.x,
        version: 6,
        isCompleted: true,
        outcome: MatchOutcome.oWin,
        winningLine: [3, 4, 5],
      );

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

      expect(find.text('You lost'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Create free account'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Create free account'));
      await tester.pumpAndSettle();

      expect(find.text('Send verification code'), findsOneWidget);
    },
  );

  testWidgets(
    'MatchResultPanel renders Opponent disconnected and Match cancelled states cleanly',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeBuilder.build(
            AppVisualTheme.ivoryEditorial,
            Brightness.light,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  MatchResultPanel(
                    match: const TicTacToeMatch(
                      matchId: 'm-disc',
                      roomId: 'r-1',
                      gameKey: 'tic-tac-toe',
                      rulesVersion: 1,
                      isRanked: true,
                      players: [],
                      board: [],
                      nextTurn: BoardMark.x,
                      version: 4,
                      isCompleted: true,
                      outcome: MatchOutcome.none,
                      winningLine: [],
                    ),
                    myMark: BoardMark.x,
                    isGuest: false,
                    rematchRequestedByMe: false,
                    rematchRequestedByOpponent: false,
                    opponentDisconnected: true,
                    onRematch: () {},
                    onNewRoom: () {},
                    onHome: () {},
                  ),
                  const SizedBox(height: 16),
                  MatchResultPanel(
                    match: const TicTacToeMatch(
                      matchId: 'm-cancel',
                      roomId: 'r-2',
                      gameKey: 'tic-tac-toe',
                      rulesVersion: 1,
                      isRanked: false,
                      players: [],
                      board: [],
                      nextTurn: BoardMark.x,
                      version: 0,
                      isCompleted: true,
                      outcome: MatchOutcome.none,
                      winningLine: [],
                    ),
                    myMark: BoardMark.x,
                    isGuest: true,
                    rematchRequestedByMe: false,
                    rematchRequestedByOpponent: false,
                    matchCancelled: true,
                    onRematch: () {},
                    onNewRoom: () {},
                    onHome: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Opponent disconnected'), findsOneWidget);
      expect(find.text('Match cancelled'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
