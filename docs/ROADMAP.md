# Post-Release & Internal Testing Roadmap

## Immediate (Internal Testing Gate)
- Attach owner's Android upload keystore (`apps/mobile/android/key.properties` + `.jks`) and generate signed release APK & AAB.
- Upload signed AAB (`com.playroom.playroom`, `1.0.0+1`) to Google Play Console Internal Testing and distribute to testers.
- Run two-device physical Android verification (camera QR join, cellular/Wi-Fi switch reconnect, haptic/sound feedback).

## Production Public Launch Gate
- Provision production SMTP credentials in Coolify secrets (`SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM_EMAIL`).
- Switch Coolify `playroom-api` environment variables to `NODE_ENV=production` and `ENABLE_TEST_OTP=false` (automatically disabling static test OTP `123456`).
- Enable Cloudflare DNS-only / Origin CA certificate if mapping a custom subdomain such as `playroom-api.kachakaran.me`.
- Verify automated PostgreSQL backups and perform a test restore into a scratch database.

## Future Product Backlog
- See [FUTURE_BACKLOG.md](FUTURE_BACKLOG.md) for multi-game registry expansion (Connect Four, Rock Paper Scissors), matchmaking queue, push notifications, and iOS TestFlight distribution.
