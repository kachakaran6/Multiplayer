import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/app/app.dart';
import 'package:playroom/core/config/app_config.dart';
import 'package:playroom/core/storage/secure_token_storage.dart';
import 'package:playroom/core/theme/app_theme_builder.dart';
import 'package:playroom/core/theme/app_theme_models.dart';
import 'package:playroom/core/theme/theme_controller.dart';
import 'package:playroom/features/auth/presentation/auth_controller.dart';
import 'package:playroom/features/onboarding/presentation/onboarding_screen.dart';
import 'package:playroom/features/onboarding/presentation/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart';

void main() {
  testWidgets(
    'SplashScreen and OnboardingScreen render across themes and narrow viewport without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeBuilder.build(
            AppVisualTheme.ivoryEditorial,
            Brightness.light,
          ),
          home: const SplashScreen(autoAdvance: false),
        ),
      );
      await tester.pump();
      expect(find.text(AppConfig.appName), findsOneWidget);
      expect(find.text('Enter playroom'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeBuilder.build(
            AppVisualTheme.graphitePress,
            Brightness.dark,
          ),
          home: const OnboardingScreen(),
        ),
      );
      await tester.pump();
      expect(
        find.text('Pull up a chair, no account required.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Next folio'));
      await tester.pumpAndSettle();
      expect(
        find.text('Share a crisp 6-character code or QR.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Next folio'));
      await tester.pumpAndSettle();
      expect(find.text('Start playing'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Settings can open Onboarding guide without blocking app launch',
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

      await tester.scrollUntilVisible(
        find.text('Playroom guide'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Playroom guide'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Playroom guide'));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    },
  );
}
