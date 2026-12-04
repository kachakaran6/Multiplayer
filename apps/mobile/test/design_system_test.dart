import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/core/theme/app_theme_builder.dart';
import 'package:playroom/core/theme/app_theme_models.dart';
import 'package:playroom/core/theme/theme_palettes.dart';
import 'package:playroom/core/widgets/widgets.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  testWidgets(
    'Tactile 3D button system supports all 6 variants and interactive states across themes',
    (tester) async {
      for (final theme in AppVisualTheme.values) {
        int primaryTaps = 0;
        int gameTaps = 0;
        int iconTaps = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppThemeBuilder.build(theme, Brightness.light),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppButton(
                      label: 'Primary Key',
                      onPressed: () => primaryTaps++,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Secondary Key',
                      variant: AppButtonVariant.secondary,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Outline Key',
                      variant: AppButtonVariant.outline,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Destructive Key',
                      variant: AppButtonVariant.destructive,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Game Action Key',
                      variant: AppButtonVariant.gameAction,
                      onPressed: () => gameTaps++,
                    ),
                    const SizedBox(height: 8),
                    AppIconButton(
                      icon: Icons.share_outlined,
                      tooltip: 'Share key',
                      onPressed: () => iconTaps++,
                    ),
                    const SizedBox(height: 8),
                    const AppButton(label: 'Disabled Key', onPressed: null),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Loading Key',
                      isLoading: true,
                      onPressed: () {},
                    ),
                    const EditorialRule(label: 'Paper Section'),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.pump();

        await tester.tap(find.text('Primary Key'));
        await tester.tap(find.text('Game Action Key'));
        await tester.tap(find.byTooltip('Share key'));

        // Hover interaction test on Desktop/Web pointer.
        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await gesture.addPointer(location: Offset.zero);
        await gesture.moveTo(tester.getCenter(find.text('Secondary Key')));
        await tester.pump();
        await gesture.removePointer();

        // Disabled button must ignore taps.
        await tester.tap(find.text('Disabled Key'));
        await tester.pump();

        expect(primaryTaps, 1);
        expect(gameTaps, 1);
        expect(iconTaps, 1);
        expect(find.text('PAPER SECTION'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  test(
    'All 3 themes x 2 modes x 5 accents maintain accessible contrast >= 4.5:1',
    () {
      for (final theme in AppVisualTheme.values) {
        for (final brightness in Brightness.values) {
          for (final accent in AppAccentColor.values) {
            final tokens = ThemePalettes.resolve(theme, brightness, accent);
            expect(
              _contrastRatio(tokens.accent, tokens.accentForeground),
              greaterThanOrEqualTo(4.5),
              reason: '${theme.id}/${brightness.name}/${accent.id} accent ink',
            );
            expect(
              _contrastRatio(tokens.textPrimary, tokens.background),
              greaterThanOrEqualTo(4.5),
              reason: '${theme.id}/${brightness.name} bg ink',
            );
            expect(
              _contrastRatio(tokens.textPrimary, tokens.paperSurface),
              greaterThanOrEqualTo(4.5),
              reason: '${theme.id}/${brightness.name} paper ink',
            );
          }
        }
      }
    },
  );
}
