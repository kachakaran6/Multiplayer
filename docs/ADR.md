# Architecture Decision Records (ADR)

## ADR-001: Repository Layout (Monorepo with Clean App Boundaries)
- **Date:** 2026-12-04
- **Status:** Accepted
- **Context:** The platform ships a Flutter mobile client and a NestJS backend API/WebSocket server, along with Docker/Coolify infrastructure and documentation.
- **Decision:** Use a single repository with explicit app boundaries:
  - `apps/mobile/` — Flutter application (`feature-first` structure under `lib/`).
  - `apps/api/` — NestJS API & Socket.IO server (`Prisma` + PostgreSQL).
  - `packages/contracts/` — Shared API/event contract documentation and JSON schemas/types.
  - `infra/` — Dockerfiles and Coolify deployment templates (plus root `docker-compose.yml` and `.env.example`).
  - `docs/`, `prompts/`, `architecture/` — Specification and living phase reports.
- **Consequences:** Single atomic commits and PRs keep client/server contracts aligned without breaking Flutter CLI tooling (`apps/mobile` is a standalone Flutter project root).

## ADR-002: Mobile Stack & Package Selection
- **Date:** 2026-12-04
- **Status:** Accepted (versions verified via `flutter pub` during Phase 1–3)
- **Decision:**
  - **State Management:** `flutter_riverpod` (compile-safe providers, clean disposal, easy test overrides).
  - **Routing:** `go_router` (declarative routes, deep-link support, clean shell navigation).
  - **HTTP Client:** `dio` (interceptors for JWT access/refresh rotation, request IDs, timeouts).
  - **Realtime:** `socket_io_client` (compatible with NestJS Socket.IO v4 gateway).
  - **Storage:** `flutter_secure_storage` (JWT access/refresh tokens + guest session token) and `shared_preferences` (theme, brightness, haptics, sound, local guest display name).
  - **QR & Deep Links:** `qr_flutter` (generation), `mobile_scanner` (camera scan triggered only on explicit user action), `app_links` (Android App Links / custom scheme fallback).
  - **Typography:** Bundled/system-safe modern sans (`Plus Jakarta Sans` or `Inter` via Google Fonts or bundled asset; prefer bundled font or `google_fonts` with offline fallback—actually bundling font assets avoids runtime network font fetches and cold-start jank).
- **Consequences:** Minimal dependency footprint, no heavy animation runtimes (Rive/Lottie omitted in V1; Flutter implicit/explicit animations used).

## ADR-003: Backend Stack, ORM & Security
- **Date:** 2026-12-04
- **Status:** Accepted
- **Decision:**
  - **Framework:** NestJS (TypeScript, strict mode) with `@nestjs/platform-socket.io`.
  - **Database & ORM:** PostgreSQL + Prisma ORM (`prisma/schema.prisma` + committed SQL migrations).
  - **Validation & Docs:** `class-validator`, `class-transformer`, `@nestjs/swagger` (`/docs` OpenAPI).
  - **Security:** `helmet`, `@nestjs/throttler`, `nodemailer` (SMTP from env only), `crypto` (HMAC/scrypt or SHA-256 + per-challenge salt / timingSafeEqual for OTP & refresh token hashing), `@nestjs/jwt`.
  - **Domain Isolation:** Pure TypeScript Tic Tac Toe engine (`GameEngine` interface + `TicTacToeEngine`) with zero NestJS/Prisma dependencies so game rules are unit-tested deterministically and reusable for future games.
- **Consequences:** Strong type safety from DB schema to DTOs, clean transactional guarantees (`prisma.$transaction`) for room joins, moves, match completion, and ratings.

## ADR-004: Centralized Brand Configuration
- **Date:** 2026-12-04
- **Status:** Accepted
- **Decision:** Centralize `AppConfig.appName` (defaulting to `Playroom`) in Flutter `lib/core/config/app_config.dart` and backend `APP_NAME` env var (defaulting to `Playroom`). Never hardcode the brand name directly in feature screens or email templates.
- **Consequences:** Renaming the product requires changing a single configuration value.

## ADR-005: V1 Ranking & Rating System
- **Date:** 2026-12-04
- **Status:** Accepted (Implemented in P7)
- **Decision:**
  - **Algorithm:** Standard Elo rating on completed ranked matches between two distinct registered players.
  - **Initial Rating:** `1000`
  - **K-Factor:** `32`
  - **Score Outcomes:** Win = `1.0`, Draw = `0.5`, Loss = `0.0`
  - **Floor:** `100` minimum rating.
  - **Minimum Matches for Ranked Badge / Public Board Eligibility:** `1` completed ranked match (with `provisional` badge until `5` matches; documented transparently in UI).
  - **Tie-Breaking Order:** `rating DESC`, `wins DESC`, `gamesPlayed ASC`, `updatedAt ASC`, `userId ASC`.
  - **Idempotency:** `RatingEvent` has a unique constraint on `(matchId, userId)` and updates run inside the same DB transaction or idempotent post-match transaction.
  - **Guest Exclusion:** Matches involving a guest never mutate `PlayerGameStats` or `RatingEvent`.
- **Consequences:** Transparent, deterministic, resistant to win-farming alone, and auditable.

## ADR-006: Theme & Design Token Architecture
- **Date:** 2026-12-04
- **Status:** Accepted (Implemented in P1)
- **Decision:** Implement `AppThemeTokens` as a Flutter `ThemeExtension<AppThemeTokens>` with semantic color, radius, spacing, elevation/border, typography, and motion tokens across 3 visual themes (`minimalist`, `chunky3d`, `aurora`) × 2 brightness modes (`light`, `dark`), controlled independently alongside `ThemeMode` (`system`, `light`, `dark`).
- **Consequences:** Zero `if (isDark)` color branching in feature widgets; future games inherit the full theme matrix automatically.
