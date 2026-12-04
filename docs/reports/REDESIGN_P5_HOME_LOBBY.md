# Redesign Phase 5 — Home, Lobby, Room Code & QR Invitation

## Summary
Redesigned the entry lobby, table creation, room pass, and QR invitation flows around the editorial paper and tactile tabletop aesthetic:

- **Home Screen** (`apps/mobile/lib/features/home/presentation/home_screen.dart` & `room_widgets.dart`):
  - Replaced stacked boxes with an editorial masthead (`TABLETOP ROOMS`), `EditorialRule` dividers, clean open `PlayerIdentityRow`, bespoke focal `GameTile` with carved miniature 3x3 board emblem, tactile `AppButtonVariant.gameAction` `"Play Tic Tac Toe"`, secondary/outline room entry buttons (`Join with code`, `Scan QR code`), and open standings ledger link.
- **Room Code Pass** (`apps/mobile/lib/core/widgets/room_widgets.dart`):
  - Ticket-style invitation pass using `SelectionArea` + `t.codeDisplayStyle` inside a recessed code plate, immediate `"Copied!"` confirmation feedback on Copy tap, and native Share action.
- **QR Invitation & Scanner** (`room_widgets.dart`, `waiting_room_screen.dart`, `qr_scanner_screen.dart`):
  - Real `QrImageView` mounted on a bright white quiet-zone plate framed with `t.borderStrong`, high-contrast `#141413` modules, animated waiting beacon (respecting reduced motion), full `expired` / `cancelled` / `loading` / `unavailable` state panels, and framed `QrScannerScreen`.

## Verification
- `flutter analyze`: `No issues found!`.
- `flutter test`: `29/29` tests + updated `home_*` goldens passing with zero Scrollable warnings or layout overflows.
