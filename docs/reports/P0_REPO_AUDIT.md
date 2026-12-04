# Phase 0 — Repository Audit & Implementation Plan

**Date:** 2026-12-04  
**Status:** Complete  

## 1. Repository & Git State Audit
- **Git remote:** `https://github.com/kachakaran6/Multiplayer.git` (`main` branch initialized and tracking `origin/main`).
- **Existing commits:**
  - `28d5df7` — `first commit` (`README.md`)
  - `d3e9fd6` — `chore: add repository config and specification kit` (`.gitignore`, `.gitattributes`, specification kit)
- **Existing files:** Documentation, prompts, event contract draft, and deployment examples only (`README_FIRST.md`, `MASTER_SPEC.md`, `CONTENTS.md`, `docs/*`, `prompts/*`, `architecture/EVENT_CONTRACTS.md`, `deployment/*`).
- **Existing application code:** None yet (`apps/mobile` and `apps/api` are greenfield).

## 2. Environment & Tooling Audit
| Tool / Runtime | Status | Observed Details |
|---|---|---|
| Flutter SDK | Available | `3.44.8` (stable), Dart `3.12.2`, `flutter doctor` reports no issues |
| Android Toolchain | Available | Android SDK `37.0.0` installed; `flutter emulators` reports 0 AVDs currently created |
| Web Targets | Available | Chrome `158.0.8127.38`, Edge `158.0.4370.45` |
| Node.js / npm | Available | Node `v24.13.0`, npm `11.1.0` |
| PostgreSQL | Installed | `postgresql-x64-18` service running; not listening on default `localhost:5432` (requires checking port or starting Docker Postgres) |
| Docker Desktop | Installed (Daemon stopped) | `C:\Program Files\Docker\Docker\resources\bin\docker.exe` present; daemon not currently running |

## 3. Specification Contradictions / Notes Flagged
1. `README_FIRST.md` line 7 references `design-system/DESIGN_SYSTEM.md`, whereas the actual file in the kit is `docs/DESIGN_SYSTEM.md`. We preserve `docs/DESIGN_SYSTEM.md` as canonical and note the path discrepancy here.
2. `deployment/.env.example` and `deployment/docker-compose.example.yml` are reference templates inside `deployment/`; Phase 1/8 will place active root `.env.example` and `docker-compose.yml` matching `docs/ARCHITECTURE.md` and `docs/DEPLOYMENT_COOLIFY.md`.
3. `MASTER_SPEC.md` excludes web/desktop client from V1 release scope (Android-first Flutter app, iOS-compatible architecture), while locally Chrome/Edge are available and headless Flutter widget/golden tests run directly via `flutter test`. Android release/APK build can be verified with `flutter build apk`, while physical-device/two-device manual QA cannot be fabricated without connected physical devices.
4. `docs/QUALITY_GATES.md` requires staging verification with real SMTP & Coolify; without operator SMTP credentials or a live Coolify target in this workspace, integration tests will use local test transports/mocks and staging gates will be explicitly marked as requiring operator credentials/infra.

## 4. Proposed Folder Structure
```text
/
  apps/
    mobile/                   # Flutter app (Riverpod, GoRouter, Dio, Socket.IO)
    api/                      # NestJS API + Socket.IO + Prisma
  packages/
    contracts/                # Shared REST/Socket event contract specs
  infra/
    coolify/                  # Coolify deployment checklist & reverse-proxy notes
  docs/
    reports/                  # Dated phase completion reports
    ADR.md                    # Architecture Decision Records
  architecture/
  deployment/
  prompts/
  .env.example
  docker-compose.yml
  README.md
```

## 5. Risk Register
1. **Flutter / Dart 3.12 package compatibility:** Pin compatible versions of `flutter_riverpod`, `go_router`, `dio`, `socket_io_client`, `flutter_secure_storage`, `shared_preferences`, `qr_flutter`, `mobile_scanner`, and `app_links`, verifying `flutter analyze` and `flutter test` after each addition.
2. **Socket.IO version parity:** Ensure NestJS `@nestjs/platform-socket.io` (Socket.IO v4) matches Dart `socket_io_client` v2/v3 protocol v4.
3. **Database availability in automated tests:** Unit/integration tests for backend services should work against real PostgreSQL when available AND remain testable deterministically in CI/local runs.
4. **No secret leakage:** Ensure `.gitignore` covers `.env*` (except `.env.example`) and no OTP/JWT/SMTP credentials appear in logs or responses.

## 6. Phase Task List (P1–P8)
- **P1:** Initialize `apps/mobile` and `apps/api`, `packages/contracts`, linting/formatting, 3×2+System theme architecture, shared component catalog, component gallery route, home/settings/shell, golden & widget tests.
- **P2:** Guest sessions, email OTP request/verify with SMTP (`nodemailer`), hashing/expiry/cooldown/rate-limit, JWT access+refresh rotation, Flutter secure storage & OTP UI.
- **P3:** Room creation, readable short codes (no O/0/I/1), atomic join, QR generation, gated QR scan + deep link handling, waiting room, expiry/cancel/full/invalid states.
- **P4:** Socket.IO gateway, pure Tic Tac Toe engine, server-authoritative turns/moves/idempotency/versioning, reconnect rehydration, board UI & animations.
- **P5:** Win/loss/draw results, dual-consent rematch, leave confirmation, connection indicator, haptics/sound settings, accessibility pass.
- **P6:** Registered profile, stats aggregation, paginated match history, safe server-verified guest-to-account upgrade design.
- **P7:** Elo rating updates (transactional & idempotent), global & Tic Tac Toe leaderboards, user rank lookup, guest exclusion.
- **P8:** Performance/security audit, release APK build, backend load/socket tests, Dockerfiles & `docker-compose.yml`, Coolify guide verification, final regression & readiness report.
