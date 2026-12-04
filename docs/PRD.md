# Product Requirements Document (PRD)

## Product
A frictionless multiplayer gaming app. V1 ships Tic Tac Toe only.

## Problem
Casual multiplayer games often make users install, register, navigate complex menus, or manually coordinate. This product reduces the time between opening the app and playing with a friend.

## Goal
A user should be able to start a Tic Tac Toe match with a friend in under a minute, ideally in a few taps, without registration.

## Personas
1. Casual guest: wants a quick game and no account.
2. Returning player: wants identity, stats and history.
3. Competitive player: wants rankings and performance comparison.

## Product outcomes
- Fast guest-to-game conversion.
- Successful room joins by code and QR.
- Reliable real-time matches.
- Optional account conversion after value is demonstrated.
- Persistent stats for registered players.
- Consistent UI across all themes and future games.

## Requirements by priority

### P0 — Must ship
- App home and Tic Tac Toe entry.
- Guest session.
- Create room.
- Join room by code.
- QR generation and scan/deep link.
- Realtime gameplay.
- Server-side validation.
- Match result and rematch.
- Reconnection.
- Three themes × light/dark.
- Docker/Coolify backend deployment.

### P1 — V1 account layer
- Email OTP registration/login.
- JWT session management.
- Profile.
- Persistent match history.
- Statistics.
- Global and Tic Tac Toe leaderboard.

### P2 — polish
- Optional nickname/avatar selection.
- Sound preferences.
- Haptic preferences.
- Account upgrade from guest.
- Better empty states and onboarding hints.

## Success metrics
Measure, do not fabricate:
- Median time from app launch to room creation.
- Median time from room code entry to game start.
- Room join success rate.
- Match completion rate.
- Reconnect recovery rate.
- OTP delivery and verification success rate.
- Crash-free sessions.
- Frame performance on representative devices.
- Registered-user retention and leaderboard engagement.

## Non-goals
No extra games, chat, social network, payments, ads, tournaments or random matchmaking in V1.

## UX principles
- Play is primary.
- Authentication is contextual and optional.
- No dead-end screens.
- Every waiting state explains what is happening.
- Every error provides a recovery action.
- Theme consistency is mandatory.
