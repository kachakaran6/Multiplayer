# Implementation status

Update this file after each phase. Do not pre-mark phases as complete.

| Phase | Status | Evidence | Blockers |
|---|---|---|---|
| P0 Repository audit | Done | [P0_REPO_AUDIT.md](reports/P0_REPO_AUDIT.md), [ADR.md](ADR.md) | None |
| P1 Foundation/design system | Done | [P1_FOUNDATION_DESIGN_SYSTEM.md](reports/P1_FOUNDATION_DESIGN_SYSTEM.md), 10/10 Flutter tests, 6/6 API tests | None |
| P2 Guest/auth/OTP | Done | [P2_GUEST_AND_OTP_AUTH.md](reports/P2_GUEST_AND_OTP_AUTH.md), 12/12 API unit + 4/4 e2e, 11/11 Flutter tests | Real SMTP staging test requires operator creds |
| P3 Rooms/code/QR | Done | [P3_ROOMS_CODE_QR.md](reports/P3_ROOMS_CODE_QR.md), API + race + E2E + 14/14 Flutter tests | Physical 2-device QA requires hardware |
| P4 Realtime Tic Tac Toe | Done | [P4_REALTIME_TIC_TAC_TOE.md](reports/P4_REALTIME_TIC_TAC_TOE.md), 5 API unit suites + 4 E2E suites (Socket.IO), 15/15 Flutter tests | Physical 2-device QA requires hardware |
| P5 Results/reconnect polish | Done | [P5_RESULTS_LIFECYCLE_POLISH.md](reports/P5_RESULTS_LIFECYCLE_POLISH.md), 17/17 Flutter tests | Physical 2-device QA requires hardware |
| P6 Profile/stats/history | Done | [P6_PROFILE_STATS_HISTORY.md](reports/P6_PROFILE_STATS_HISTORY.md), 20/20 API unit + 7/7 E2E, 19/19 Flutter tests | None |
| P7 Rankings | Done | [P7_RANKINGS.md](reports/P7_RANKINGS.md), 9 API unit suites + 6 E2E suites, 20/20 Flutter tests | None |
| P8 Release/deployment | Done (local gates) | [P8_RELEASE_READINESS.md](reports/P8_RELEASE_READINESS.md), 9 API unit + 7 E2E/load suites, 26/26 Flutter tests, release APK built | Docker daemon boot, Coolify staging, real SMTP, physical device QA require external infra/hardware |
| Redesign P1 Audit & Proposal | Done | [REDESIGN_P1_AUDIT_PROPOSAL.md](reports/REDESIGN_P1_AUDIT_PROPOSAL.md), [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) | None |
| Redesign P2 Theme Tokens & Materials | Done | [REDESIGN_P2_THEME_TOKENS.md](reports/REDESIGN_P2_THEME_TOKENS.md), `flutter analyze` (0 issues), 26/26 Flutter tests + 12 goldens | None |
| Redesign P3 Shared Components & 3D Buttons | Done | [REDESIGN_P3_COMPONENTS.md](reports/REDESIGN_P3_COMPONENTS.md), `flutter analyze` (0 issues), 27/27 Flutter tests | None |
| Redesign P4 Auth & Onboarding | Done | [REDESIGN_P4_AUTH_ONBOARDING.md](reports/REDESIGN_P4_AUTH_ONBOARDING.md), `flutter analyze` (0 issues), 29/29 Flutter tests | None |
| Redesign P5 Home, Lobby, Code & QR | Done | [REDESIGN_P5_HOME_LOBBY.md](reports/REDESIGN_P5_HOME_LOBBY.md), `flutter analyze` (0 issues), 29/29 Flutter tests + updated home goldens | None |
| Redesign P6 Game Board & Results | Done | [REDESIGN_P6_GAME_RESULTS.md](reports/REDESIGN_P6_GAME_RESULTS.md), `flutter analyze` (0 issues), 30/30 Flutter tests + updated game goldens | None |
| Redesign P7 Profile, Rankings & Settings | Done | [REDESIGN_P7_PROFILE_SETTINGS.md](reports/REDESIGN_P7_PROFILE_SETTINGS.md), `flutter analyze` (0 issues), 30/30 Flutter tests + updated goldens | None |
| Redesign P8 Responsive, A11y & Regression | Done | [REDESIGN_P8_VERIFICATION.md](reports/REDESIGN_P8_VERIFICATION.md), 9/9 API unit suites (21 tests), `flutter analyze` (0 issues), 31/31 Flutter tests, APK built, Chrome UI verified | None |
| Prod P1–P4 Audit, Light/Dark & 5 Accents | Done | [PROD_P1_AUDIT.md](reports/PROD_P1_AUDIT.md), [PROD_P2_P4_THEMES_ACCENTS.md](reports/PROD_P2_P4_THEMES_ACCENTS.md), 32/32 Flutter tests (30 theme/mode/accent WCAG pairs) | None |
| Prod P5–P7 Coolify Deploy, Test OTP & Live E2E | Done | Deployed `https://playroom-api.141.148.214.132.sslip.io` (`running:healthy`), `/health` & `/ready` 200 OK, live 2P WSS & Postgres E2E passed, `ENABLE_TEST_OTP` verified | Production SMTP credentials awaited before strict `NODE_ENV=production` cutover |
| Prod P8–P11 Android Build, Handover Docs & QA | Ready (Awaiting Signing Key) | [HANDOVER.md](HANDOVER.md), [CHECKLIST.md](CHECKLIST.md), [BUGS.md](BUGS.md), APK + AAB built cleanly | Release keystore (`key.properties`/`.jks`) & Play Console Internal Testing upload await owner credentials |

## Current known issues
- `README_FIRST.md` references `design-system/DESIGN_SYSTEM.md`; canonical path is `docs/DESIGN_SYSTEM.md`.
- Docker daemon is stopped locally; Docker Compose boot, Coolify staging deployment, real SMTP delivery, and physical 2-device QA remain external environment gates.
- `npm audit --omit=dev` flags 4 transitive advisories under `@prisma/config` (`deepmerge-ts`/`effect`); runtime app packages (`nodemailer`, `nestjs`, `socket.io`) have 0 reported advisories.

## Decisions / ADR index
- [2026-12-04] [ADR-001](ADR.md#adr-001-repository-layout-monorepo-with-clean-app-boundaries): Monorepo layout (`apps/mobile`, `apps/api`, `packages/contracts`, `infra/`).
- [2026-12-04] [ADR-002](ADR.md#adr-002-mobile-stack--package-selection): Flutter stack (`flutter_riverpod`, `go_router`, `dio`, `socket_io_client`, `flutter_secure_storage`, `shared_preferences`).
- [2026-12-04] [ADR-003](ADR.md#adr-003-backend-stack-orm--security): NestJS + Prisma + PostgreSQL + Socket.IO + pure domain game engine.
- [2026-12-04] [ADR-004](ADR.md#adr-004-centralized-brand-configuration): Centralized `AppConfig.appName` (`Playroom` default).
- [2026-12-04] [ADR-005](ADR.md#adr-005-v1-ranking--rating-system): Elo rating (Initial=1000, K=32, Floor=100, tie-breakers).
- [2026-12-04] [ADR-006](ADR.md#adr-006-theme--design-token-architecture): `AppThemeTokens` `ThemeExtension` (3 themes × light/dark/system).
