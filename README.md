# Multiplayer

A modular, mobile-first multiplayer gaming platform built with **Flutter**, **NestJS**, **PostgreSQL**, **Prisma**, and **Socket.IO**. V1 ships **Tic Tac Toe** with frictionless guest play, optional passwordless email OTP accounts, short-code and QR/deep-link room joins, server-authoritative real-time gameplay, match history, statistics, and Elo leaderboards across three visual themes (**Minimalist**, **Chunky 3D**, **Aurora**) in Light, Dark, and System modes.

## Repository Structure

```text
/
  apps/
    mobile/                 # Flutter client (Riverpod, GoRouter, Dio, Socket.IO)
    api/                    # NestJS REST + Socket.IO server + Prisma
  packages/
    contracts/              # Shared API & event contract docs
  infra/
    coolify/                # Coolify deployment runbook
  docs/                     # PRD, Architecture, Design System, Phase Plan & Reports
  prompts/                  # Phase execution prompts
  docker-compose.yml        # Local API + PostgreSQL stack
  .env.example              # Safe environment placeholder template
```

## Quick Start

### 1. Environment
Copy `.env.example` to `.env` and fill in local/staging values (never commit `.env`).

### 2. Backend (`apps/api`)
```bash
cd apps/api
npm install
npx prisma generate
npm run lint
npm run typecheck
npm run build
npm test
npm run test:e2e
```

To run with Docker Compose:
```bash
docker compose up -d --build
docker compose exec api npx prisma migrate deploy
docker compose logs -f api
```

### 3. Mobile (`apps/mobile`)
```bash
cd apps/mobile
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Documentation
- [MASTER_SPEC.md](MASTER_SPEC.md) — Canonical product & engineering specification
- [docs/PHASE_PLAN.md](docs/PHASE_PLAN.md) — Phased implementation plan
- [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) — Theme matrix & shared component system
- [docs/IMPLEMENTATION_STATUS.md](docs/IMPLEMENTATION_STATUS.md) — Current build & verification tracker
- [infra/coolify/DEPLOYMENT_RUNBOOK.md](infra/coolify/DEPLOYMENT_RUNBOOK.md) — Production Coolify deployment guide
