import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/app/app.dart';
import 'package:playroom/core/network/api_client.dart';
import 'package:playroom/core/storage/secure_token_storage.dart';
import 'package:playroom/core/theme/theme_controller.dart';
import 'package:playroom/features/auth/domain/auth_models.dart';
import 'package:playroom/features/auth/presentation/auth_controller.dart';
import 'package:playroom/features/profile/data/profile_stats_repository.dart';
import 'package:playroom/features/profile/domain/profile_stats_models.dart';
import 'package:playroom/features/profile/presentation/profile_stats_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart';

class RegisteredFakeAuthRepository extends FakeAuthRepository {
  @override
  Future<SessionIdentity?> restoreSavedSession() async {
    return const SessionIdentity(
      actorType: SessionActorType.user,
      id: 'user-1',
      displayName: 'Samira',
      email: 'samira@example.com',
      accessToken: 'user-jwt',
      refreshToken: 'refresh-jwt',
    );
  }
}

class FakeProfileStatsRepository implements ProfileStatsRepository {
  bool shouldFail = false;

  @override
  Future<PlayerStats> getTicTacToeStats() async {
    if (shouldFail) {
      throw const ApiException(message: 'Stats temporarily unavailable.');
    }
    return const PlayerStats(
      gameKey: 'tic-tac-toe',
      gamesPlayed: 12,
      wins: 8,
      losses: 2,
      draws: 2,
      winRate: 67,
      rating: 1124,
      currentStreak: 3,
      bestStreak: 5,
      provisional: false,
    );
  }

  @override
  Future<MatchHistoryPage> getMatchHistory({
    required String currentUserId,
    int page = 1,
    int limit = 15,
  }) async {
    if (page == 1) {
      return MatchHistoryPage(
        items: [
          MatchHistoryItem(
            matchId: 'm1',
            opponentName: 'Jordan',
            outcomeLabel: 'Won',
            isWin: true,
            isDraw: false,
            isRanked: true,
            playedAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
        ],
        page: 1,
        limit: 1,
        total: 2,
      );
    }
    return MatchHistoryPage(
      items: [
        MatchHistoryItem(
          matchId: 'm2',
          opponentName: 'Taylor',
          outcomeLabel: 'Draw',
          isWin: false,
          isDraw: true,
          isRanked: true,
          playedAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
      page: 2,
      limit: 1,
      total: 2,
    );
  }
}

void main() {
  testWidgets(
    'Registered Profile displays stats, paginated history, and load more',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
            authRepositoryProvider.overrideWithValue(
              RegisteredFakeAuthRepository(),
            ),
            profileStatsRepositoryProvider.overrideWithValue(
              FakeProfileStatsRepository(),
            ),
          ],
          child: const PlayroomApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();

      expect(find.text('Samira'), findsOneWidget);
      expect(find.text('1124'), findsOneWidget);
      expect(find.text('67%'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('vs Jordan'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('vs Jordan'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Load more matches'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Load more matches'));
      await tester.pumpAndSettle();

      expect(find.text('vs Taylor'), findsOneWidget);
      expect(find.text('Load more matches'), findsNothing);
    },
  );

  testWidgets('Profile displays retry panel when stats fail to load', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = FakeProfileStatsRepository()..shouldFail = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
          authRepositoryProvider.overrideWithValue(
            RegisteredFakeAuthRepository(),
          ),
          profileStatsRepositoryProvider.overrideWithValue(repo),
        ],
        child: const PlayroomApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();

    expect(find.text('Could not load stats'), findsOneWidget);
    repo.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('1124'), findsOneWidget);
  });
}
