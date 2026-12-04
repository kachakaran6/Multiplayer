# Redesign Phase 2 — Theme Tokens, Typography, Materials & Elevation

## Summary
Replaced the initial V1 theme palettes (`Minimalist`, `Aurora`, `Chunky 3D`) with the **Premium Paper & Tactile 3D Design System** across three distinct visual themes, each with coherent Light and Dark variants (6 complete palettes):

1. **Ivory Editorial** (`ivory_editorial`, backward-compatible with stored `'minimalist'`)
   - Warm ivory paper stock (`#F6F2E9` Light, `#1B1916` Dark) with subtle procedural paper grain and terracotta/amber editorial accents.
2. **Graphite Press** (`graphite_press`, backward-compatible with stored `'aurora'`)
   - Press-inspired stone & deep graphite surfaces (`#ECEEEF` Light, `#121417` Dark) with slate/brass restrained accents and layered bevel contrast.
3. **Soft Clay** (`soft_clay`, backward-compatible with stored `'chunky3d'`)
   - Warm sand, limestone, and ceramic clay (`#F2EAE1` Light, `#1E1916` Dark) with deeper sculpted dimensional depth and terracotta/sage accents.

## Files Changed
- `apps/mobile/lib/core/theme/app_theme_models.dart` — renamed `AppVisualTheme` values (`ivoryEditorial`, `graphitePress`, `softClay`) while keeping `fromId()` compatibility mapping for persisted IDs.
- `apps/mobile/lib/core/theme/app_theme_tokens.dart` — added semantic surface & depth tokens (`primarySurface`, `secondarySurface`, `paperSurface`, `raisedSurface`, `recessedSurface`, `borderStrong`, `secondaryAccent`, `shadowAmbient`, `shadowKey`, `highlightEdge`, `elevationFlat`, `elevationRaised`, `elevationFloating`, `buttonDepth`, `paperGrainOpacity`, `codeDisplayStyle`).
- `apps/mobile/lib/core/theme/theme_palettes.dart` — defined all 6 complete paper/tactile palettes and typography hierarchies.
- `apps/mobile/lib/core/theme/paper_material.dart` — added `PaperDepth` layered shadows and `PaperGrainOverlay` subtle procedural canvas grain.
- `apps/mobile/lib/core/theme/app_theme_builder.dart` — wired semantic material tokens into Flutter `ThemeData`.
- `apps/mobile/lib/core/theme/theme_controller.dart`, `apps/mobile/lib/core/widgets/app_surface.dart`, `app_button.dart`, `game_widgets.dart`, `apps/mobile/test/widget_test.dart` — updated theme enum/label references and regenerated the 12 golden snapshots.

## Verification
- `dart format lib test`: formatted cleanly.
- `flutter analyze`: `No issues found!`.
- `flutter test --update-goldens`: `26/26` tests passed across unit, widget, and golden suites (`home_*` and `game_*` across all 6 theme/mode variants).
