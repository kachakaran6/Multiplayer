import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/app/app.dart';
import 'package:playroom/app/router/app_router.dart';
import 'package:playroom/core/storage/secure_token_storage.dart';
import 'package:playroom/core/theme/app_theme_models.dart';
import 'package:playroom/core/theme/theme_controller.dart';
import 'package:playroom/features/auth/presentation/auth_controller.dart';
import 'package:playroom/features/tic_tac_toe/presentation/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart';
import 'tic_tac_toe_test.dart';

void main() {
  for (final theme in AppVisualTheme.values) {
    for (final appearance in [AppAppearance.light, AppAppearance.dark]) {
      testWidgets('Game golden - ${theme.id}_${appearance.id}', (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({
          'playroom.visual_theme': theme.id,
          'playroom.appearance': appearance.id,
        });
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

        await expectLater(
          find.byType(PlayroomApp),
          matchesGoldenFile('goldens/game_${theme.id}_${appearance.id}.png'),
        );
      });
    }
  }
}
