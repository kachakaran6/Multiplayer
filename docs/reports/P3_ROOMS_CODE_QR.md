# Phase 3 Report — Rooms, Readable Codes, QR & Deep Links

**Date:** 2026-12-04  
**Status:** Done (two-physical-device QA requires connected hardware)  

## 1. Completed Deliverables
- **Backend Games & Rooms (`apps/api/src/modules/games/`, `rooms/`):**
  - `GET /games`: Lists enabled games (`tic-tac-toe`).
  - `POST /rooms`: Generates unique 6-char readable codes (`ABCDEFGHJKLMNPQRSTUVWXYZ23456789`, excluding `0/O/1/I`), stores HMAC-SHA256 `codeHash`, assigns host to seat X, returns `inviteUri` & `customSchemeUri`.
  - `POST /rooms/join`: Case-insensitive & deep-link normalized join, atomic conditional `updateMany` preventing concurrent double-joins, host self-join rejection, idempotent second-player retry, automatic expiry transition (`EXPIRED`), and initial `Match` creation inside transaction.
  - `GET /rooms/:code` & `POST /rooms/:id/cancel`: Room status retrieval and host-only waiting room cancellation.
  - `GET /join/:code`: Public HTML deep-link fallback landing page with custom-scheme launch link and manual code display.
- **Mobile Rooms, QR & Deep Links (`apps/mobile/lib/`):**
  - `DeepLinkParser`: Normalizes raw codes, `https://.../join/CODE`, and `playroom://join/CODE`.
  - `WaitingRoomScreen`: Live `RoomCodePanel` (copy/share), `QrImageView` (`qr_flutter`), `PlayerWaitingSlot` (X & O), `ConnectionStatusBadge`, and `Cancel room` flow.
  - `QrScannerScreen` (`mobile_scanner`): Requests camera permission only when user opens scan action, with direct manual code fallback if permission is denied.
  - `showJoinCodeSheet`: Validated uppercase room code entry with inline server error recovery.
  - `AndroidManifest.xml` & `Info.plist`: Configured `CAMERA` permission, `NSCameraUsageDescription`, and `playroom://join` deep-link handling via `app_links`.

## 2. Verification & Evidence
| Check | Command | Outcome |
|---|---|---|
| API Lint, Typecheck & Build | `npm run lint && npm run typecheck && npm run build` | Passed |
| API Unit & Race Tests | `npm test` (`apps/api`) | Passed (5 suites, including concurrent join race test) |
| API E2E Tests | `npm run test:e2e` (`apps/api`) | Passed (3 suites, 5/5 tests) |
| Flutter Analyze | `flutter analyze` (`apps/mobile`) | Passed (No issues found) |
| Flutter Tests | `flutter test` (`apps/mobile`) | Passed (14/14 tests) |

## 3. Notes & Remaining Gate
- Two-physical-device join test over separate networks cannot be executed in this headless environment without attached physical phones; automated unit, race-condition, E2E, and widget tests pass.

## 4. Next Phase
- **Phase 4:** Realtime Tic Tac Toe (`Socket.IO` gateway, pure authoritative server game engine, move idempotency/versioning, reconnect rehydration, and live interactive board UI).
