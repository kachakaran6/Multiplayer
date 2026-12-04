# Phase-by-phase implementation plan

Do not skip phases. Each phase ends with a working build and a report.

## Phase 0 — Repository inspection and implementation plan
**Tasks**
- Inspect existing repository, files, tooling, Git state and current implementation.
- Identify existing code worth retaining.
- Propose final folder structure and dependency choices.
- Identify risks and package compatibility.
- Do not overwrite or regenerate a working project blindly.

**Exit gate**
- Written repo audit, architecture decision record, task checklist, no unexplained destructive changes.

## Phase 1 — Foundation and design system
**Tasks**
- Initialize Flutter app and NestJS backend workspace (monorepo or separate apps; document choice).
- Establish linting, formatting, environment configuration and CI-ready scripts.
- Implement theme architecture: Minimalist, Chunky 3D, Aurora × Light/Dark/System.
- Build reusable tokens and components: buttons, text fields, cards/surfaces, app bars, dialogs, sheets, avatars, player badges, loading/error/empty states.
- Build app shell, navigation, home screen and theme settings.
- Add screenshot/demo route for component gallery.

**Exit gate**
- All six theme/mode combinations render correctly.
- Components have all states.
- No hard-coded one-off colors in feature screens.
- Flutter analyze and tests pass.
- UI review on narrow and large phone sizes.

## Phase 2 — Guest identity and optional authentication
**Tasks**
- Guest session endpoint and client flow.
- Email OTP request/verify endpoints.
- SMTP integration through environment configuration.
- OTP hashing, expiry, resend cooldown, attempt limit and rate limiting.
- JWT access and refresh sessions.
- Secure token storage in Flutter.
- Login/register screens styled using shared components.
- Logout and expired-session behavior.

**Exit gate**
- Guest can use core app without account.
- OTP arrives through configured SMTP in staging.
- Invalid, expired, reused and rate-limited OTP tests pass.
- Secrets are not logged or committed.

## Phase 3 — Room and invitation system
**Tasks**
- Create room.
- Generate short readable code.
- Join by code.
- Generate QR containing safe deep link.
- Scan QR only after user action/permission.
- Room waiting state and player seat management.
- Expiry, cancellation, full room, invalid code states.
- Deep-link handling and manual fallback.

**Exit gate**
- Two physical devices join the same room by code and QR.
- Race conditions and duplicate joins are tested.
- Room expiry and cancellation work.

## Phase 4 — Realtime Tic Tac Toe
**Tasks**
- Socket.IO gateway.
- Authoritative server game engine.
- Turn, cell, room-membership and match-state validation.
- Canonical game state broadcast.
- Client board and move animations.
- Move version/idempotency.
- Result detection on server.
- Disconnect/reconnect and state rehydration.
- Leave and rematch flows.

**Exit gate**
- Full match works on two physical devices over separate networks.
- Illegal/out-of-turn/stale moves are rejected.
- Reconnect restores exact board/turn/result.
- No duplicate socket listeners or duplicate moves.

## Phase 5 — Results and match lifecycle polish
**Tasks**
- Win/loss/draw result screen.
- Rematch agreement.
- New room/home actions.
- Connection indicators.
- Loading, timeout and error recovery.
- Haptics and optional sound.
- Accessibility semantics.

**Exit gate**
- All game lifecycle paths pass manual QA.
- Animations do not block input or navigation.

## Phase 6 — Registered player profile and statistics
**Tasks**
- Profile API and screen.
- Match history API and paginated UI.
- Stats aggregation.
- Associate only server-verified registered matches.
- Guest-to-account upgrade design and safe claim flow if implemented.

**Exit gate**
- Registered stats persist across devices and sessions.
- Pagination, empty state and error states work.

## Phase 7 — Rankings
**Tasks**
- Document rating algorithm and tie-breaking.
- Implement transactional rating updates on completed matches.
- Global leaderboard.
- Tic Tac Toe leaderboard.
- Pagination and user’s own rank lookup.
- Guest exclusion from permanent ranked stats.

**Exit gate**
- Unit tests verify rating updates, draws, ties and repeat matches.
- No duplicate rating update for same match.
- Leaderboards are stable and privacy-safe.

## Phase 8 — Performance, security and release readiness
**Tasks**
- Flutter profile/release performance audit.
- Backend load and socket lifecycle testing.
- Dependency and security review.
- Crash/error handling.
- App icon, splash, app metadata and store preparation if requested.
- Docker Compose clean-install test.
- Coolify staging deployment and rollback test.
- Backup and restore test.
- Full regression across six theme/mode combinations.

**Exit gate**
- All quality gates pass with evidence.
- No P0/P1 defects.
- Staging deployment verified.
- Release checklist signed off.

## Rules for every phase
- Start by reading existing code and the relevant docs.
- Make the smallest coherent change.
- Do not rewrite unrelated working modules.
- Keep build runnable.
- Add/update tests with implementation.
- Run formatting, static analysis, tests and build.
- Capture screenshots for visual changes.
- Update `docs/IMPLEMENTATION_STATUS.md`.
- Report files changed, decisions, commands run, results, known issues and next phase.
- Do not claim a command passed unless it was actually executed.
