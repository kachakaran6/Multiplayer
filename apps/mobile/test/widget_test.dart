import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/app/app.dart';
import 'package:playroom/core/storage/secure_token_storage.dart';
import 'package:playroom/core/theme/app_theme_models.dart';
import 'package:playroom/core/theme/app_theme_tokens.dart';
import 'package:playroom/core/theme/theme_controller.dart';
import 'package:playroom/features/auth/presentation/auth_controller.dart';
import 'package:playroom/features/settings/presentation/component_gallery_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart';

void main() {
  testWidgets(
    'Home and navigation render cleanly across all 6 theme/mode combinations',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      for (final visualTheme in AppVisualTheme.values) {
        for (final appearance in [AppAppearance.light, AppAppearance.dark]) {
          await prefs.setString('playroom.visual_theme', visualTheme.id);
          await prefs.setString('playroom.appearance', appearance.id);

          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey('${visualTheme.id}_${appearance.id}'),
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
                authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
              ],
              child: const PlayroomApp(),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Play Tic Tac Toe'), findsOneWidget);
          expect(find.text('Join with code'), findsOneWidget);
          expect(find.text('Scan QR code'), findsOneWidget);

          final context = tester.element(find.text('Play Tic Tac Toe'));
          final tokens = AppThemeTokens.of(context);
          expect(tokens.visualTheme, visualTheme);
          expect(
            tokens.brightness,
            appearance == AppAppearance.light
                ? Brightness.light
                : Brightness.dark,
          );
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets(
    'Home screen renders without overflow on small (360x640) and large (430x932) sizes with 1.3x text scale',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      for (final size in const [Size(360, 640), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
              authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            ],
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
              child: const PlayroomApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    },
  );

  testWidgets('Theme and appearance selections persist in SharedPreferences', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: const PlayroomApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Appearance & settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Violet'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Graphite Press'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Graphite Press'));
    await tester.pumpAndSettle();

    expect(prefs.getString('playroom.visual_theme'), 'graphite_press');
    expect(prefs.getString('playroom.appearance'), 'dark');
    expect(prefs.getString('playroom.accent_color'), 'violet');
  });

  testWidgets(
    'Component Gallery renders all shared components across themes without errors',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          ],
          child: const PlayroomApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Appearance & settings'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Component Gallery'), 200);
      await tester.tap(find.text('Component Gallery'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(ComponentGalleryScreen), findsOneWidget);
      expect(find.text('Live Theme Matrix'), findsOneWidget);

      await tester.tap(find.text('Soft Clay'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    },
  );
}
