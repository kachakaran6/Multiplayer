# Architecture and engineering guide

## Recommended repository layout

```text
/
  apps/
    mobile/                 # Flutter
    api/                    # NestJS
  packages/
    contracts/              # Shared API/event contract documentation or generated schemas
  infra/
    docker/
    coolify/
  docs/
  prompts/
  .env.example
  docker-compose.yml
  README.md
```

If a monorepo creates friction for Flutter tooling, use a clearly documented two-repository layout. Do not force a monorepo at the cost of developer experience.

## Flutter feature-first layout

```text
lib/
  app/
    app.dart
    router/
    bootstrap/
  core/
    config/
    network/
    realtime/
    storage/
    errors/
    logging/
    theme/
    widgets/
    accessibility/
  features/
    home/
      data/
      domain/
      presentation/
    guest/
    auth/
    rooms/
    tic_tac_toe/
    results/
    profile/
    statistics/
    leaderboard/
    settings/
```

Every new game must be a feature module under `features/<game_key>/` and use shared `core/theme`, `core/widgets`, identity, room and realtime abstractions.

## NestJS modules

```text
src/
  main.ts
  app.module.ts
  common/
    auth/
    decorators/
    filters/
    guards/
    interceptors/
    pipes/
    logger/
  config/
  database/
  modules/
    auth/
    guests/
    users/
    games/
    rooms/
    realtime/
    matches/
    statistics/
    leaderboards/
    health/
```

Keep game rules in a domain/service layer that can be tested without NestJS or a database. Keep transport adapters separate from game logic.

## Server authority model
- Server creates and owns room state.
- Server assigns X/O seats.
- Server owns turn order, move validation and result.
- Client sends commands, not state snapshots.
- Database transaction commits accepted moves and match result.
- Socket broadcasts only after successful commit.
- Reconnect asks server for canonical room/match state.
- Room code is an invitation identifier, not authorization by itself; validate room state and apply limits.

## Suggested game engine contract
Create a game module contract that future games can implement:
- `gameKey`
- `validateMove(state, player, move)`
- `applyMove(state, player, move)`
- `getOutcome(state)`
- `serializePublicState(state)`
- `getSupportedPlayerCount()`
- `getRulesVersion()`

Tic Tac Toe implements this contract first. Do not over-engineer a plugin framework before there is a second game, but keep boundaries clean.

## Database principles
- PostgreSQL is the source of truth.
- Use migrations, foreign keys and indexes.
- Use transactions for seat assignment, accepted moves, match completion and rating changes.
- Add unique constraints for one move number per match and idempotency keys.
- Store timestamps in UTC.
- Never store plaintext OTPs or raw refresh tokens.
- Use a room-code representation that supports lookup without leaking sequential IDs.

## Realtime reliability
- Authenticate sockets with guest or user session credentials.
- Authorize every room event against membership.
- Validate payload schemas.
- Include `matchVersion` / `moveNumber`.
- Use acknowledgement responses for commands.
- Handle duplicate client retries idempotently.
- On reconnect, rejoin authorized room and fetch canonical state.
- Backoff with jitter on reconnect.
- Clean up listeners when screens/services are disposed.
- Do not create one socket connection per widget.

## API conventions
- Version API if breaking changes become necessary.
- Consistent envelope and error codes.
- DTO validation at boundary.
- OpenAPI documentation.
- Pagination uses stable cursor or documented page model.
- Never return email in public leaderboard data.
