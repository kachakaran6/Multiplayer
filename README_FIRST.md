# Multiplayer Gaming Platform — Antigravity Build Kit

**Purpose:** Give Antigravity one complete, implementation-ready product specification for a Flutter multiplayer gaming app. V1 contains exactly one game: Tic Tac Toe.

## Start here
1. Read `MASTER_SPEC.md` completely.
2. Read `docs/PRD.md`, `docs/ARCHITECTURE.md`, and `design-system/DESIGN_SYSTEM.md`.
3. Follow `docs/PHASE_PLAN.md` strictly in phase order.
4. Before implementing each phase, use the matching prompt in `prompts/PHASE_PROMPTS.md`.
5. After every phase, run the relevant checks in `docs/QUALITY_GATES.md`.
6. Do not mark a phase complete without evidence: code, tests, screenshots where applicable, and a concise report.

## Non-negotiable product rules
- Mobile app: Flutter. Backend: NestJS. Database: PostgreSQL. Authentication: JWT.
- Real-time multiplayer: Socket.IO/WebSockets. Server is authoritative for game state and turn validation.
- Guest play is first-class. Login is optional and must never block a user from creating/joining a casual match.
- Email OTP verification is used for account registration/login where applicable. SMTP credentials are environment variables and must never be committed.
- V1 has Tic Tac Toe only. Do not build other games, tournaments, chat, subscriptions, coins, or speculative features.
- Room join must be frictionless through a short code or QR scan.
- Three complete visual themes must be implemented: Minimalist, Chunky 3D, and Aurora (the additional creative theme). Every theme must support both light and dark mode.
- All themes share the same components, spacing rules, typography scale, interaction behavior, accessibility baseline, and screen architecture. Theme changes visuals, not UX behavior.
- No generic template-looking or "vibe-coded" screens. Use polished, intentional, production-quality UI.
- Performance, responsiveness, clarity, and delightful game interactions are primary requirements.
- Backend must be Docker-ready and deployable through Coolify.

## Project naming
The product name is intentionally not fixed. Use a centralized `APP_NAME`/brand configuration and a temporary neutral name such as `Playroom` only for local development. Do not hard-code the temporary name throughout the app.

## Expected deliverables
- Working Flutter application.
- Working NestJS API and WebSocket gateway.
- PostgreSQL schema and migrations.
- OTP email verification through configurable SMTP.
- Guest and registered-user flows.
- Create room / join by code / join by QR.
- Real-time Tic Tac Toe with reconnect and rematch.
- Match history, registered-user stats, global ranking and Tic Tac Toe ranking.
- Three themes × light/dark modes.
- Automated tests, manual QA checklist, Docker Compose, Coolify deployment guide, `.env.example` files.
- Documentation and phase completion reports.

## Build discipline
Do not generate a huge amount of code in one pass. Inspect the repository first, establish conventions, implement one phase at a time, keep the app runnable, and fix regressions before continuing.
