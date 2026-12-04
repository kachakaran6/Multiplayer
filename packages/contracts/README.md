# Shared API & Realtime Contracts

This directory documents the canonical REST and Socket.IO contracts shared between `apps/api` (NestJS) and `apps/mobile` (Flutter).

- REST OpenAPI schema is served by `apps/api` at `/docs` (Swagger) and exported as JSON during API verification.
- Realtime Socket.IO events are defined in `architecture/EVENT_CONTRACTS.md` and `packages/contracts/events.schema.json`.
