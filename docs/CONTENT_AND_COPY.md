# Product content and microcopy guide

## Voice
Friendly, confident, concise, playful but not childish. Avoid technical language in player-facing UI.

## Core labels
- Primary action: "Play Tic Tac Toe"
- Create: "Create room"
- Join: "Join with code"
- Scan: "Scan QR code"
- Waiting: "Waiting for your opponent"
- Copy: "Copy code"
- Share: "Share invite"
- Rematch: "Play again"
- Result: "You won", "You lost", "It's a draw"
- Guest prompt: "Keep your stats and match history"
- Guest CTA: "Create free account"

## Error copy principles
Explain what happened and the next action:
- Invalid code: "That room code doesn't look right. Check it and try again."
- Expired room: "This room has expired. Create a new room to play."
- Full room: "This room already has two players."
- Connection: "Connection interrupted. Reconnecting…"
- Reconnect failure: "Couldn't reconnect yet. Check your internet and try again."
- OTP expiry: "That code has expired. Request a new one."
- OTP mismatch: "That code isn't correct. Try again."

Do not expose stack traces, internal IDs, database errors, SMTP errors or security details to players.

## Empty states
- No history: "Your matches will appear here after you play."
- No leaderboard data: "Rankings will appear as players complete ranked matches."
- Waiting room: "Share your code or QR to invite a player."

Avoid fake sample rankings in production.
