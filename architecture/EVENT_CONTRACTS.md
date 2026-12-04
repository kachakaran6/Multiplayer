# Realtime event contract draft

All payloads require schema validation. Final DTOs and types must be implemented and versioned with the backend.

## Client commands
- `room:join`: roomCode, clientRequestId
- `game:move`: matchId, cellIndex (0..8), expectedMoveNumber, idempotencyKey
- `game:rematch:request`: matchId, clientRequestId
- `game:leave`: roomId, clientRequestId

## Server events
- `room:state`: roomId, status, players (public identity only), gameKey
- `room:player_joined`: roomId, player public data
- `room:player_left`: roomId, playerId, reconnect deadline if applicable
- `game:started`: matchId, gameKey, rulesVersion, initial public state
- `game:state`: matchId, version, board, nextTurn, status, outcome
- `game:move_rejected`: code, safe user message, current version
- `game:completed`: matchId, outcome, winner public identity, final state
- `game:rematch_requested`: requesting player public identity
- `game:rematch_started`: new matchId and initial state
- `connection:status`: playerId, status

## Rules
- Never accept a client board snapshot.
- Never trust client-supplied player role.
- Authenticate and authorize every command.
- Return an acknowledgement for commands.
- Deduplicate retries.
- Broadcast only after committed state changes.
- Keep public player payloads free of email and private identifiers.
