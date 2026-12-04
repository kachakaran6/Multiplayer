import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/app/app.dart';
import 'package:playroom/app/router/app_router.dart';
import 'package:playroom/core/storage/secure_token_storage.dart';
import 'package:playroom/core/theme/theme_controller.dart';
import 'package:playroom/features/auth/presentation/auth_controller.dart';
import 'package:playroom/features/leaderboard/presentation/leaderboard_controller.dart';
import 'package:playroom/features/profile/presentation/profile_stats_controller.dart';
import 'package:playroom/features/rooms/presentation/room_controller.dart';
import 'package:playroom/features/tic_tac_toe/presentation/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart';
import 'leaderboard_test.dart';
import 'profile_stats_test.dart';
import 'rooms_test.dart';
import 'tic_tac_toe_test.dart';

void main() {
  testWidgets(
    'All primary routes render without overflow across 360x640, 390x844, and 430x932 at 1.3x scale with reduced motion',
    (tester) async {
      const viewports = [
        Size(360, 640),
        Size(390, 844),
        Size(430, 932),
      ];
      const routes = [
        AppRoutes.home,
        AppRoutes.rankings,
        AppRoutes.profile,
        AppRoutes.settings,
        AppRoutes.signIn,
        '${AppRoutes.gameBase}/K7M2P9',
      ];

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures();
      });

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);

      for (final size in viewports) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        for (final route in routes) {
          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();
          final router = createAppRouter(initialLocation: route);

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
                leaderboardRepositoryProvider.overrideWithValue(
                  FakeLeaderboardRepository(),
                ),
                roomsRepositoryProvider.overrideWithValue(
                  FakeRoomsRepository(),
                ),
                realtimeGameClientProvider.overrideWithValue(
                  FakeRealtimeGameClient(),
                ),
              ],
              child: MediaQuery(
                data: const MediaQueryData(
                  textScaler: TextScaler.linear(1.3),
                  disableAnimations: true,
                ),
                child: PlayroomApp(router: router),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(
            tester.takeException(),
            isNull,
            reason: 'Unexpected exception on $route at $size',
          );
        }
      }
    },
  );
}
