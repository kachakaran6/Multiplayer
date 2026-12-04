# Redesign Phase 3 — Shared Components & 3D Button System

## Summary
Implemented the tactile layered 3D button system and paper surface components across all themes (`Ivory Editorial`, `Graphite Press`, `Soft Clay`) in both Light and Dark modes:

- **Tactile 3D Button & Icon System** (`apps/mobile/lib/core/widgets/app_button.dart`):
  - Layered construction with a physical bottom pedestal rim (`t.buttonDepth`), ambient cast shadow, top-edge specular catchlight, and crisp border.
  - All **6 design-system variants** + quiet link button:
    1. `primary`: accented keycap with deepened bottom pedestal
    2. `secondary`: raised paper/stone plaque
    3. `outline`: editorial bordered key with crisp paper edge
    4. `destructive`: restrained oxide-crimson warning key
    5. `gameAction`: deeper board-game action plaque using `t.secondaryAccent`
    6. `AppIconButton`: 48x48 tactile square icon keycap
    - Plus `tertiary` for low-emphasis editorial actions.
  - Full state support: **default**, **hover** (`MouseRegion`), **pressed** (Y-axis depression compressing rim shadow), **disabled** (flat recessed well), **loading** (inline spinner preserving layout), and **focused** (`FocusableActionDetector` + `t.focus` ring).
- **Paper Surfaces & Editorial Dividers** (`apps/mobile/lib/core/widgets/app_surface.dart`):
  - Added `AppSurfaceVariant.paper`, `raised`, `recessed` plus `PaperGrainOverlay` integration and `EditorialRule`.
- **Recessed Inputs, Monograms & Ledgers** (`app_inputs.dart`, `player_widgets.dart`, `data_rows.dart`, `feedback_widgets.dart`):
  - Recessed input wells, 6-box letterpress `AppOtpInput`, bookplate `PlayerAvatar` medallions, hairline-bordered badges, dialogs, bottom sheets, and toasts.
- **Component Gallery** (`component_gallery_screen.dart`):
  - Expanded to display all 6 button variants, button states, and `Paper / Raised / Recessed` surface tokens live across all 6 theme/mode pairings.

## Verification
- Added `apps/mobile/test/design_system_test.dart` exercising all 6 variants, hover/tap/disabled/loading states, and `EditorialRule` across all 3 visual themes.
- `flutter analyze`: `No issues found!`.
- `flutter test`: `27/27` tests passing cleanly.
