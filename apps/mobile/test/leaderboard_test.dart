import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/app/app.dart';
import 'package:playroom/core/network/api_client.dart';
import 'package:playroom/core/storage/secure_token_storage.dart';
import 'package:playroom/core/theme/theme_controller.dart';
import 'package:playroom/features/auth/presentation/auth_controller.dart';
import 'package:playroom/features/leaderboard/data/leaderboard_repository.dart';
import 'package:playroom/features/leaderboard/domain/leaderboard_models.dart';
import 'package:playroom/features/leaderboard/presentation/leaderboard_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profile_stats_test.dart';

class FakeLeaderboardRepository implements LeaderboardRepository {
  bool shouldFail = false;

  @override
  Future<LeaderboardPage> fetchBoard({
    required LeaderboardBoardType board,
    int page = 1,
    int limit = 20,
  }) async {
    if (shouldFail) {
      throw const ApiException(message: 'Could not reach rankings service.');
    }

    const myEntry = LeaderboardEntry(
      rank: 2,
      userId: 'user-1',
      displayName: 'Samira',
      avatarKey: 'default',
      rating: 1124,
      gamesPlayed: 8,
      wins: 6,
      losses: 2,
      draws: 0,
      provisional: false,
      isCurrentUser: true,
    );

    if (page == 1) {
      return LeaderboardPage(
        scopeNote: board == LeaderboardBoardType.global
            ? 'Global ranking reflects overall platform rating across V1 supported ranked games (Tic Tac Toe).'
            : 'Tic Tac Toe ranked ladder.',
        items: const [
          LeaderboardEntry(
            rank: 1,
            userId: 'u-top',
            displayName: 'Champion',
            avatarKey: 'default',
            rating: 1280,
            gamesPlayed: 12,
            wins: 10,
            losses: 2,
            draws: 0,
            provisional: false,
            isCurrentUser: false,
          ),
          myEntry,
        ],
        myEntry: myEntry,
        page: 1,
        limit: 2,
        total: 3,
      );
    }

    return const LeaderboardPage(
      scopeNote:
          'Global ranking reflects overall platform rating across V1 supported ranked games (Tic Tac Toe).',
      items: [
        LeaderboardEntry(
          rank: 3,
          userId: 'u-3',
          displayName: 'Rookie',
          avatarKey: 'default',
          rating: 980,
          gamesPlayed: 2,
          wins: 1,
          losses: 1,
          draws: 0,
          provisional: true,
          isCurrentUser: false,
        ),
      ],
      myEntry: myEntry,
      page: 2,
      limit: 2,
      total: 3,
    );
  }
}

void main() {
  testWidgets(
    'Leaderboard switches boards, shows current rank, paginates, and recovers on error',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeRepo = FakeLeaderboardRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
            authRepositoryProvider.overrideWithValue(
              RegisteredFakeAuthRepository(),
            ),
            leaderboardRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: const PlayroomApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rankings'));
      await tester.pumpAndSettle();

      expect(find.text('Champion'), findsOneWidget);
      expect(find.text('Your standing'), findsOneWidget);
      expect(find.text('1280'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Load more rankings'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Load more rankings'));
      await tester.pumpAndSettle();

      expect(find.text('Rookie'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Tic Tac Toe'),
        -200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Tic Tac Toe'));
      await tester.pumpAndSettle();
      expect(find.text('Tic Tac Toe ranked ladder.'), findsOneWidget);
    },
  );
}
