# Redesign Phase 7 — Profile, Match History, Rankings & Settings

## Summary
Completed the editorial paper & tactile 3D redesign across Profile, Rankings, Settings, and bottom navigation shell:

- **Profile Screen** (`apps/mobile/lib/features/profile/presentation/profile_screen.dart`):
  - Styled as a clean player dossier (`PLAYER DOSSIER` eyebrow, hero sheet identity card, open ruled `Statistics` grid of `StatMetric` tiles, and hairline-led `Record` list of `MatchHistoryRow` items).
- **Rankings / Leaderboard Screen** (`apps/mobile/lib/features/leaderboard/presentation/leaderboard_screen.dart`):
  - Editorial `ELO LEDGER` header, tactile `primary` / `outline` board toggle (`Global` vs `Tic Tac Toe`), ruled `Your Standing` plaque, and tabular rating ladder.
- **Settings & Theme Studio** (`apps/mobile/lib/features/settings/presentation/settings_screen.dart`):
  - Multi-layer swatch previews (`_ThemeSwatchSample`) displaying paper ground, raised plaque, accent ink, and secondary ink for **Ivory Editorial**, **Graphite Press**, and **Soft Clay**.
  - Segmented Light/Dark/System buttons, ruled feedback toggles (`Haptics`, `Sound effects`), Resources (`Playroom guide`, `Component Gallery`), and updated design colophon.
- **Shell Navigation Bar** (`apps/mobile/lib/app/router/app_router.dart`):
  - Bound to `t.paperSurface` with a crisp hairline top rule (`t.border`).

## Verification
- `flutter analyze`: `No issues found!`.
- `flutter test`: `30/30` tests + all regenerated goldens passing cleanly.
