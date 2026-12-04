# Phase 2 Report — Guest Identity & Email OTP Authentication

**Date:** 2026-12-04  
**Status:** Done (staging real SMTP delivery requires operator credentials)  

## 1. Completed Deliverables
- **PostgreSQL Migration & Seed (`apps/api/prisma/`):**
  - Generated deterministic initial SQL migration `prisma/migrations/20261204000000_init/migration.sql` and `migration_lock.toml`.
  - Added `prisma/seed.ts` seeding `tic-tac-toe` `GameDefinition`.
- **Backend Auth, Guest, Users & SMTP (`apps/api/src/`):**
  - `POST /guest/session`: Issues ephemeral guest identity + signed JWT (`GuestIdentity` stores HMAC-SHA256 hash only).
  - `POST /auth/otp/request`: Email normalization, per-email hourly rate limit, resend cooldown, prior challenge superseding, per-challenge salted HMAC-SHA256 OTP hash, non-enumerating generic response, no plaintext OTP logged.
  - `POST /auth/otp/verify`: Constant-time `timingSafeEqual` verification, expiry enforcement, max-attempts lockout, atomic one-time consumption (`consumedAt`), creates/verifies `User`, issues short-lived access JWT + rotatable `RefreshSession`.
  - `POST /auth/refresh` & `POST /auth/logout`: Atomic refresh token rotation with reuse-theft detection (revokes all active sessions on replay) and idempotent logout revocation.
  - `GET /me` & `PATCH /me`: Unified `SessionAuthGuard` for both guest and registered sessions.
  - `MailService`: Configurable `nodemailer` SMTP transport from environment variables with branded HTML + plain-text OTP email template.
- **Flutter Auth & Secure Storage (`apps/mobile/lib/`):**
  - `FlutterSecureTokenStorage` (`flutter_secure_storage`) + `MemoryTokenStorage`.
  - `ApiClient` (`Dio`) with Bearer token injection, automatic 401 refresh rotation, and safe error mapping.
  - `AuthController` (Riverpod Notifier): Non-blocking instant guest startup, remote guest session sync, nickname update, email OTP request/verify flow, sign-out, and expired-session notice.
  - `SignInScreen` & `OtpVerifyScreen` built with shared `AppTextField`, `AppOtpInput`, `AppButton`, and `AppSurface`.

## 2. Verification & Evidence
| Check | Command | Outcome |
|---|---|---|
| API Lint & Typecheck & Build | `npm run lint && npm run typecheck && npm run build` | Passed |
| API Unit Tests | `npm test` (`apps/api`) | Passed (4 suites, 12/12 tests) |
| API E2E Tests | `npm run test:e2e` (`apps/api`) | Passed (2 suites, 4/4 tests) |
| Flutter Analyze | `flutter analyze` (`apps/mobile`) | Passed (No issues found) |
| Flutter Tests | `flutter test` (`apps/mobile`) | Passed (11/11 tests including OTP/guest auth flow + 6 goldens) |

## 3. Notes & Remaining Gate
- Real SMTP delivery in staging requires operator `SMTP_*` environment variables on the target server (verified locally via mocked `nodemailer` transport in `mail.service.spec.ts` and `auth-guest.e2e-spec.ts`).

## 4. Next Phase
- **Phase 3:** Room creation, readable short codes, atomic join, QR generation, gated QR scan, deep links, and waiting room.
