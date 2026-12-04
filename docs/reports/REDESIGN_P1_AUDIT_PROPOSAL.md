# Redesign Phase 1 — Repository Audit & Design System Proposal

**Date:** 2026-12-04  
**Status:** Complete  

## 1. Existing UI Architecture Audit
- **Framework & State:** Flutter `3.44.8` (Dart `3.12.2`), `flutter_riverpod` `3.5.0`, `go_router` `18.1.5`, `shared_preferences`, `flutter_secure_storage`, `dio`, `socket_io_client`, `qr_flutter`, `mobile_scanner`, `app_links`, `share_plus`, `uuid`. No new packages will be added.
- **Current Theme Layer (`lib/core/theme/`):**
  - `app_theme_models.dart`, `app_theme_tokens.dart`, `theme_palettes.dart`, `app_theme_builder.dart`, `theme_controller.dart`.
  - Currently implements `Minimalist`, `Chunky 3D`, and `Aurora` themes (Light/Dark/System). Only `Chunky 3D` uses tactile bottom depth; other themes appear generic/flat with standard rounded cards and blue accent shadows.
- **Current Shared Components (`lib/core/widgets/`):**
  - `AppSurface`, `AppButton`, `AppIconButton`, `AppTextField`, `AppCodeInput`, `AppOtpInput`, `PlayerAvatar`, `PlayerIdentityRow`, `PlayerWaitingSlot`, `ConnectionStatusBadge`, `GameTile`, `RoomCodePanel`, `QrPanel`, `TurnIndicator`, `TicTacToeBoard`, `TicTacToeCell`, `ResultBanner`, `StatMetric`, `LeaderboardRow`, `MatchHistoryRow`, `AppStatePanel`, `AppSkeleton`, `AppToast`, `showAppDialog`, `showAppBottomSheet`.
- **Current Screens (`lib/features/` & `lib/app/router/app_router.dart`):**
  - `HomeScreen`, `SignInScreen`, `OtpVerifyScreen`, `WaitingRoomScreen`, `QrScannerScreen`, `join_code_sheet.dart`, `GameScreen`, `MatchResultPanel`, `ProfileScreen`, `LeaderboardScreen`, `SettingsScreen`, `ComponentGalleryScreen`.
  - **Missing screens/flows noted in redesign spec:** Editorial `SplashScreen` / `OnboardingScreen` (non-blocking for casual guest play), dedicated `MatchCancelled` / `OpponentDisconnected` result variants, and `PaperMaterial` / subtle grain layer.

## 2. Visual Critique of Current UI
1. **Card overuse & generic layout:** `HomeScreen`, `ProfileScreen`, and `GameScreen` wrap nearly every section in identical bordered rounded containers instead of using editorial whitespace, typographic hierarchy, and hairline dividers.
2. **Inconsistent 3D tactility:** Only one theme has physical button depth; buttons lack layered top highlights, ambient + key shadow pairs, hover states, focus rings, and a dedicated `gameAction` plaque variant.
3. **Board & pieces:** `TicTacToeBoard` currently looks like 9 floating rounded tiles inside a box rather than a physical tabletop board with recessed wells/ruled dividers and sculpted X/O pieces.

## 3. Proposed Design System & File Plan
- **Themes (Light & Dark each = 6 combinations + System):**
  - **Theme A — Ivory Editorial** (`ivoryEditorial`, backward-compatible with stored `'minimalist'`): Warm ivory paper (`#FAF6EE`), natural linen (`#F3EDE0`), ink charcoal (`#1C1917`), muted terracotta (`#8F472E`) and editorial sage (`#3D614D`).
  - **Theme B — Graphite Press** (`graphitePress`, backward-compatible with stored `'aurora'`): Deep carbon graphite (`#111317` dark / `#ECECE8` light), press plate surfaces, soft off-white ink (`#EEEBE4`), restrained letterpress brass (`#C5A667` / `#705A2E`).
  - **Theme C — Soft Clay** (`softClay`, backward-compatible with stored `'chunky3d'`): Warm stone/sand (`#F2E9DF` light / `#1D1815` dark), sculpted clay surfaces, burnt sienna (`#BF5534` / `#DF7857`) & slate-teal (`#3A6663`).
- **Files to Update Across Phases 2–8:**
  - **Phase 2:** `lib/core/theme/app_theme_models.dart`, `app_theme_tokens.dart`, `theme_palettes.dart`, `app_theme_builder.dart`, `lib/core/widgets/paper_surface.dart` (procedural subtle paper grain & layered shadows).
  - **Phase 3:** `lib/core/widgets/app_button.dart` (6 variants × 6 states), `app_surface.dart`, `app_inputs.dart`, `feedback_widgets.dart`, `player_widgets.dart`, `data_rows.dart`.
  - **Phase 4:** `lib/features/onboarding/presentation/splash_screen.dart`, `onboarding_screen.dart`, `lib/features/auth/presentation/sign_in_screen.dart`, `otp_verify_screen.dart`, `lib/app/router/app_router.dart`.
  - **Phase 5:** `lib/features/home/presentation/home_screen.dart`, `lib/core/widgets/room_widgets.dart`, `lib/features/rooms/presentation/waiting_room_screen.dart`, `join_code_sheet.dart`, `qr_scanner_screen.dart`.
  - **Phase 6:** `lib/core/widgets/game_widgets.dart`, `lib/features/tic_tac_toe/presentation/game_screen.dart`, `lib/features/results/presentation/match_result_panel.dart`.
  - **Phase 7:** `lib/features/profile/presentation/profile_screen.dart`, `lib/features/leaderboard/presentation/leaderboard_screen.dart`, `lib/features/settings/presentation/settings_screen.dart`, `component_gallery_screen.dart`.
  - **Phase 8:** `test/*.dart`, refreshed 12 golden PNGs + Chrome screenshots, responsive/a11y/reduced-motion audit.

## 4. Non-Negotiable Preservation Commitments
- Zero backend API/Socket.IO/Prisma breaking changes.
- Guest play remains immediate with zero mandatory login/onboarding gate.
- All existing auth, OTP, room code, real QR (`qr_flutter`), scanner (`mobile_scanner`), match history, stats, and Elo ranking integrations preserved intact.
