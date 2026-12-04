# Release & Testing Readiness Checklist

## Visual Design & Theming
- [x] Full Light, Dark, and System mode support across all screens, sheets, dialogs, and board widgets
- [x] Persistent theme mode (`playroom.appearance`) and immediate live switching
- [x] Five selectable accent colors (`Royal Blue #527FE8`, `Emerald #279B78`, `Violet #8666D9`, `Amber #D69A36`, `Rose #D66F83`) persisted via `playroom.accent_color`
- [x] Live theme/accent preview and settings studio UI (`SettingsScreen`)
- [x] Paper & tactile 3D surface/button consistency with >= 4.5:1 WCAG contrast verified across all 30 theme/mode/accent combinations

## Backend Deployment & Testing Configuration
- [x] Provisioned PostgreSQL 16 (`playroom-postgres`) & NestJS API (`playroom-api`) on Coolify (`oracle-2`)
- [x] Applied Prisma schema migrations cleanly on live Postgres (`20261204000000_init`)
- [x] Valid TLS & reverse proxy health probes (`https://playroom-api.141.148.214.132.sslip.io/health` & `/ready`)
- [x] Non-production static test OTP `123456` gated by `NODE_ENV !== 'production' && ENABLE_TEST_OTP=true`
- [x] Unit test proving `NODE_ENV=production` rejects `123456` even if `ENABLE_TEST_OTP=true`
- [ ] Configure real production SMTP credentials and switch Coolify to `NODE_ENV=production` + `ENABLE_TEST_OTP=false` prior to public launch

## End-to-End Verification
- [x] Guest session creation & `/me` profile update verified against live Coolify API
- [x] OTP authentication, invalid code rejection, refresh token rotation, and logout revocation verified live
- [x] Room creation, invalid code rejection, and 2-player join verified live
- [x] Unauthenticated Socket.IO rejection + two-player WebSocket (`wss://`) gameplay, turn checks, disconnect/reconnect recovery, win detection, history, Elo stats, and leaderboards verified live against Postgres

## Android Release & Play Console
- [x] Added `<uses-permission android:name="android.permission.INTERNET"/>` to `AndroidManifest.xml`
- [x] Pointed Flutter default `AppConfig` API URL to deployed HTTPS backend (`https://playroom-api.141.148.214.132.sslip.io`)
- [x] Wired `android/key.properties` release signing support cleanly in `build.gradle.kts`
- [x] Built release APK & AAB cleanly
- [ ] Provide production upload keystore (`.jks` + `key.properties`) for signed release build
- [ ] Upload signed AAB to Google Play Console Internal Testing track
