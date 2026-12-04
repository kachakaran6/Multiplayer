# MASTER PRODUCT & ENGINEERING SPECIFICATION
## Multiplayer Gaming Platform — V1

**Document status:** Source of truth for product, UX, architecture, implementation, and release.
**Release scope:** Android-first Flutter app; iOS-compatible architecture.
**Initial game:** Tic Tac Toe only.

---

# 1. Product vision

Create a premium, fast, mobile-first multiplayer gaming platform where two people can start a game together with almost no friction.

The primary journey:

**Open app → Choose Tic Tac Toe → Create room or join room → Share a short code / scan QR → Play immediately.**

Users may remain guests forever. Users who choose to register gain persistent match history, statistics, profile identity, and competitive rankings.

This is not intended to be a one-off Tic Tac Toe app. It is a game platform foundation. Future games should plug into shared platform capabilities (identity, rooms, invitations, realtime transport, player profiles, stats, rankings, theme system) without changing the platform foundation.

## Product principles
1. **Play first:** no forced account creation before a casual match.
2. **Fewest possible steps:** code and QR joining should feel instant.
3. **Fair play:** backend validates every move and owns authoritative game state.
4. **Consistent quality:** every game follows shared UI, interaction, accessibility, and performance standards.
5. **Extensible architecture:** future games are modules, not rewrites.
6. **Premium craft:** purposeful motion, refined typography, thoughtful spacing, polished empty/loading/error states.
7. **Fast by default:** avoid unnecessary startup work, network calls, heavy dependencies, and over-rendering.

# 2. V1 scope

## Included
- Flutter mobile app.
- Guest session with generated guest identity.
- Optional account registration/login.
- Email OTP verification through SMTP.
- Create private Tic Tac Toe room.
- Join room by short code.
- Join room by QR scan/deep link.
- Waiting room with host/opponent state.
- Online real-time Tic Tac Toe.
- Server-side turn validation and win/draw detection.
- Disconnect/reconnect handling.
- Rematch flow.
- Match result screen.
- Registered-user profile and match history.
- Registered-user personal statistics.
- Global platform ranking foundation (V1 ranking is based on Tic Tac Toe because it is the only game).
- Game-specific Tic Tac Toe leaderboard.
- Three visual themes, each with light and dark mode.
- Settings for theme and appearance.
- Dockerized backend and PostgreSQL; Coolify deployment readiness.

## Explicitly excluded from V1
- Any game other than Tic Tac Toe.
- Public matchmaking / random opponents.
- Tournaments and leagues.
- Chat, voice, video, social feed, friend graph.
- In-app purchases, subscriptions, ads, coins, rewards.
- AI opponent.
- Spectator mode.
- Complex anti-cheat or ELO seasons.
- Web/desktop client.
Do not quietly add excluded features. Record ideas in `docs/FUTURE_BACKLOG.md`.

# 3. Users and modes

## Guest
- Can open the app without registration.
- Can create a room and invite another player.
- Can join through code or QR.
- Can play and see the result.
- Can use a temporary display name such as "Guest 4821"; allow editing a local nickname if easy.
- Guest match history is local/temporary and is not included in permanent public rankings.
- Show a gentle, non-blocking prompt after a match: create an account to keep history and compete. Never interrupt gameplay with signup.

## Registered
- Register with email and OTP verification.
- Login with verified email and OTP (passwordless is preferred for V1).
- Has a stable user profile.
- Match history and statistics persist on server.
- Eligible for global and Tic Tac Toe leaderboard.
- Can log out and request account deletion (deletion flow can be a documented release requirement if not included in initial MVP; do not expose a fake control).

## Guest-to-account upgrade
Provide a future-safe account linking design. If a guest upgrades, ask whether to associate eligible local guest history. Do not silently merge identities or trust client-submitted match outcomes. Only server-verified completed matches can be attached.

# 4. Core user journeys

## A. First launch
1. Launch quickly into a polished home screen.
2. No mandatory onboarding carousel.
3. Show game tile for Tic Tac Toe and a clear Play action.
4. User can create/join without login.
5. Explain account benefits only contextually.

## B. Create room
1. Tap Play / Create Room.
2. Backend creates a room with secure, short, human-friendly code.
3. Show room code with copy/share action and QR code.
4. Show host as Player X and waiting slot for Player O.
5. Host can cancel room.
6. When second player joins, both receive a ready event and enter the game.
7. Do not expose internal database IDs in invitation links.

## C. Join by code
1. Tap Join with Code.
2. Enter code with uppercase normalization and friendly input.
3. Validate format locally, then server-side.
4. Show clear states: joining, room not found, room full, room expired, network issue.
5. On success, join waiting/game state immediately.

## D. Join by QR
1. QR contains a universal/deep link with an opaque room token or short code.
2. If app is installed, open the app directly to the join confirmation/room.
3. If camera permission denied, offer manual code entry.
4. Never request camera permission at launch; request only when the user chooses Scan.
5. Validate the token server-side. QR content must not contain secrets or personal data.

## E. Gameplay
- 3×3 board.
- X/O player identity and turn indicator.
- Board cells have large touch targets.
- Only active player's valid turn can be submitted.
- Pending move feedback is immediate, but authoritative confirmation comes from server.
- Prevent duplicate taps and stale moves.
- Show opponent connection status without alarming language.
- Result is derived by server, never trusted from client.
- Rematch requires both players to agree; rematch creates a fresh match/round safely.
- Leave action confirms if match is active.

## F. Results
- Clear win/loss/draw result.
- Show concise match summary.
- Actions: Rematch, New Room, Home.
- Registered users can open stats/history.
- Guests see a calm optional account invitation.

# 5. Functional requirements

## Identity and OTP
- Passwordless email OTP.
- Registration: email → request OTP → verify OTP → create account/session.
- Login: email → request OTP → verify OTP → issue access/refresh tokens.
- OTP expires after a configurable short period (recommended 5 minutes).
- Rate-limit OTP requests and verification attempts by email and IP/device signals.
- Store only a secure hash of OTP, never plaintext.
- Enforce one-time use.
- Use generic responses where needed to reduce account enumeration.
- SMTP configuration only through environment variables.
- Do not log OTP values, full tokens, or SMTP credentials.
- Resend cooldown and clear expiry feedback.
- Email templates must be branded, readable, responsive, and include expiry guidance.
- JWT access token short-lived; refresh token rotation/revocation strategy documented.
- Guest session is separate from registered auth and has limited permissions.

## Room and invitations
- Short code should be human-readable and avoid ambiguous characters (O/0, I/1).
- Codes are unique among active rooms, case-insensitive.
- Room has lifecycle: waiting, active, completed, cancelled, expired.
- Room expiry configurable; waiting rooms should expire automatically.
- Maximum players: 2.
- A player cannot occupy both seats in the same room unless local mode is explicitly selected.
- Room creation and join must be atomic to avoid race conditions.
- QR and code resolve to the same join service.
- Use deep-link scheme/app links with a documented fallback.

## Tic Tac Toe game rules
- Board is nine cells.
- Valid marks: X and O.
- Players alternate.
- First player to complete a row, column, or diagonal wins.
- If all cells fill without a winner, draw.
- Server validates player identity, match status, turn, cell index, and idempotency.
- Server emits canonical state after accepted/rejected move.
- Client may optimistically animate a tap but must reconcile to server state.
- No client-side result is authoritative.

## Statistics and leaderboards
For registered accounts:
- Games played.
- Wins.
- Losses.
- Draws.
- Win rate.
- Current win streak.
- Best win streak (optional if reliably calculated).
- Recent match history.
- Global ranking.
- Tic Tac Toe ranking.

Ranking V1:
- Use a documented rating system (recommended simple Elo-like rating) or a transparent points system.
- Avoid ranking solely by raw win count.
- Define initial rating, K factor, draw handling, minimum matches for ranked status, tie-breaking, and ranking update transactionally.
- Guests are excluded from permanent public leaderboards.
- The "global" ranking UI must be clearly explained: in V1 it reflects overall platform ranking across currently supported ranked games, which means Tic Tac Toe only. Do not imply multiple games exist.
- Do not expose private email addresses in leaderboards.

# 6. UI/UX and design direction

The UI must look intentionally designed and premium. Avoid generic scaffold screens, default Material appearance, random gradients, excessive cards, excessive rounded rectangles, clutter, emoji icons, and inconsistent spacing.

## Three themes
Every theme must work in both Light and Dark modes.

### Theme A — Minimalist
- Calm, precise, premium.
- Strong typography and generous but efficient whitespace.
- Neutral surfaces, restrained accent color.
- Thin borders, subtle elevation, minimal decoration.
- Game board is the hero.
- Ideal for users who prefer clarity and focus.

### Theme B — Chunky 3D
- Tactile, playful, game-like.
- Layered buttons with visible depth and controlled shadows.
- Slightly bolder typography and stronger surface contrast.
- Pressed states visibly compress / translate.
- Game cells and primary actions feel physical.
- Avoid childish clutter, excessive bevels, or low-contrast decoration.
- Must remain accessible and polished.

### Theme C — Aurora (creative third theme)
- Atmospheric, premium, modern gaming identity.
- Deep ink / midnight surfaces in dark mode; soft mist surfaces in light mode.
- Restrained aurora-inspired accent blends and luminous edge details.
- Use gradients sparingly and only as a controlled brand treatment.
- Strong contrast and restrained motion; no neon overload or glow everywhere.
- Distinct visual personality without changing layout or interaction.

## Theme/appearance matrix
- Theme choice: Minimalist / Chunky 3D / Aurora.
- Appearance choice: System / Light / Dark.
- All 9 combinations must be tested.
- Theme and appearance preferences persist locally.
- Changing theme must not reset game state or navigation.
- Components must use semantic tokens, not hard-coded colors.

## Shared design system
Create a single source of truth for:
- Color tokens per theme and mode.
- Typography (font family, weights, sizes, line heights).
- Spacing scale.
- Radius scale.
- Elevation/shadow tokens.
- Motion durations/curves.
- Icon sizing and stroke weight.
- Button variants and states.
- Form field variants and states.
- Dialog/sheet patterns.
- Empty/loading/error/success states.
- Haptics and sound policy.
- Responsive layout breakpoints.
- Accessibility and contrast.

## Game extension rule
Every future game must use the platform's shared:
- App shell and navigation.
- Theme provider and semantic tokens.
- Typography and spacing.
- Button, input, dialog, sheet, loading and error components.
- Player identity and avatar patterns.
- Room/invite components.
- Match status and connection indicators.
- Result and rematch patterns.
- Analytics/event naming conventions.
A future game may define its own board/gameplay components, but must not introduce a competing design system or arbitrary colors/typography.

# 7. Motion, haptics, audio
- Motion should communicate state, not decorate every element.
- Use short, smooth transitions; avoid blocking navigation.
- Taps should have subtle feedback; invalid moves may use a distinct but restrained haptic.
- Win animation should feel satisfying but not delay actions.
- Respect device reduced-motion settings where possible.
- Sound is optional and controllable; default behavior should be considerate.
- Never rely on color alone to communicate whose turn or a win state.

# 8. Accessibility and usability
- Minimum comfortable touch target around 48 logical pixels.
- Readable typography and contrast in all themes.
- Screen-reader labels for board cells and controls.
- Support larger system text without clipping.
- Keyboard-safe forms.
- Camera permission requested only on scan action.
- Network and reconnect messages must be understandable.
- Error messages explain what the user can do next.

# 9. Performance requirements
Targets are engineering goals to measure on representative mid-range Android devices, not claims to fake:
- Cold start: optimize toward under 2 seconds where practical; measure actual release build.
- Home screen should render without waiting for nonessential API calls.
- Avoid loading leaderboard/profile data before requested.
- No blocking synchronous work on UI isolate.
- Use lazy lists for histories/leaderboards.
- Keep animations smooth; target 60 FPS and support higher refresh rates when available.
- Minimize package count and app size.
- Use caching for stable profile/config data.
- WebSocket reconnect with backoff and jitter.
- Avoid reconnect loops and duplicate event subscriptions.
- Profile release builds, not only debug builds.

# 10. Technical architecture

## Mobile
- Flutter / Dart.
- Feature-first modular folder structure.
- State management: choose one mature approach (Riverpod recommended) and use it consistently.
- Navigation: GoRouter recommended.
- HTTP: Dio or package:http; choose one.
- WebSocket: Socket.IO client compatible with backend.
- Secure storage for tokens.
- SharedPreferences or equivalent for theme/guest preferences.
- QR scanner and QR generator packages selected after compatibility review.
- Use maintained packages with recent releases and clear licensing.
- Avoid unnecessary abstraction and package sprawl.

## Backend
- NestJS with modular feature boundaries.
- REST for identity, profile, stats, room creation/join, history and leaderboards.
- Socket.IO gateway for live room/game events.
- PostgreSQL as source of truth.
- ORM: Prisma recommended, or TypeORM if already established. Choose one only.
- DTO validation and typed contracts.
- OpenAPI/Swagger for REST API.
- Structured logging, request IDs, health endpoints.
- Rate limiting and secure headers.
- Database migrations committed to repository.

## Server-authoritative realtime
- Client sends intent: make move at cell index.
- Server authenticates socket/session, verifies room membership, validates turn and board state, commits transaction, then broadcasts canonical state.
- Use match version / move number to reject stale actions.
- Use idempotency keys for move retry safety.
- Reconnect rehydrates authoritative state from server.
- Do not trust client clock, player role, winner, score, or board state.

# 11. Suggested domain model

Exact schema may evolve, but preserve these concepts:
- User: id, email, emailVerifiedAt, displayName, avatarKey, createdAt, updatedAt.
- GuestIdentity: id, guestTokenHash, displayName, createdAt, expiresAt.
- OtpChallenge: id, email, codeHash, purpose, expiresAt, consumedAt, attemptCount, createdAt.
- RefreshSession: id, userId, tokenHash, expiresAt, revokedAt, createdAt.
- GameDefinition: id/key, displayName, enabled, rankingEnabled, version.
- Room: id, codeHash or protected code representation, gameKey, status, host identity, guest/registered seat references, expiresAt, createdAt.
- Match: id, roomId, gameKey, status, playerX, playerO, winner, result, startedAt, completedAt, version.
- Move: id, matchId, playerId, cellIndex, moveNumber, createdAt.
- PlayerGameStats: userId, gameKey, gamesPlayed, wins, losses, draws, rating, currentStreak, bestStreak, updatedAt.
- RatingEvent: matchId, userId, beforeRating, afterRating, delta, createdAt.

Use appropriate foreign keys, indexes, unique constraints and transactions. Avoid storing unnecessary personal information. Do not store OTP plaintext or raw refresh tokens.

# 12. API contract outline

REST endpoints (final naming can be refined but maintain equivalent capabilities):
- POST /auth/otp/request
- POST /auth/otp/verify
- POST /auth/refresh
- POST /auth/logout
- POST /guest/session
- GET /me
- PATCH /me
- POST /rooms
- POST /rooms/join
- GET /rooms/:code
- POST /rooms/:id/cancel
- GET /games
- GET /games/tic-tac-toe/stats
- GET /leaderboards/global
- GET /leaderboards/tic-tac-toe
- GET /matches
- GET /matches/:id
- GET /health
- GET /ready

Socket events (document exact payloads and authorization):
Client → server:
- room:join
- game:move
- game:rematch:request
- game:leave
- room:heartbeat (only if needed; prefer transport presence)

Server → client:
- room:state
- room:player_joined
- room:player_left
- game:started
- game:state
- game:move_rejected
- game:completed
- game:rematch_requested
- game:rematch_started
- connection:status

Every event must have DTO validation, authorization, versioning where relevant, and documented error codes.

# 13. Security
- HTTPS/WSS in production.
- Hash OTP and refresh tokens.
- Rate-limit OTP and room creation/join attempts.
- Validate all input server-side.
- Restrict CORS to configured app/web origins where applicable.
- Do not expose SMTP credentials, JWT secrets, database credentials, or raw tokens in logs.
- Use parameterized ORM queries.
- Apply room membership authorization to every socket event.
- Prevent room code brute force with rate limits and sufficient entropy.
- Avoid personally identifiable information in public APIs.
- Use dependency scanning and lockfiles.
- Production secrets belong in Coolify environment configuration, never in Git.

# 14. Observability
- `/health` checks process health.
- `/ready` checks required dependencies such as database connectivity.
- Structured logs with request/correlation IDs.
- Track non-sensitive operational events: room created, join success/failure category, match started/completed, reconnect count, OTP delivery status (never OTP value).
- Do not add a heavyweight analytics service unless explicitly approved.
- Include error boundaries and graceful failure states on Flutter.

# 15. Deployment
- Dockerfile for NestJS backend.
- Docker Compose for local development with backend and PostgreSQL; optional Redis profile only if needed.
- Production PostgreSQL should use persistent storage and backups.
- Coolify deployment guide must include domain, environment variables, health checks, persistent database, migrations, TLS, backups, and rollback.
- Do not expose PostgreSQL publicly unless absolutely necessary; use private internal networking.
- Use separate staging and production environments.
- SMTP provider details are supplied by the operator through environment variables.

# 16. Acceptance definition
V1 is complete only when:
- Guest can create a room and another guest can join via code.
- Guest can join via QR/deep link.
- Two devices can play a complete match in real time.
- Server rejects illegal/out-of-turn/stale moves.
- Disconnect/reconnect restores correct state.
- Rematch works safely.
- Registered user can verify email using OTP delivered through configured SMTP.
- Registered user match history and stats persist.
- Global and Tic Tac Toe leaderboards return valid data.
- All three themes work in both light and dark mode across all core screens.
- App passes quality gates and manual device testing.
- Docker Compose works from a clean checkout.
- Coolify deployment instructions are validated against a real staging deployment.
- No secrets are committed.
