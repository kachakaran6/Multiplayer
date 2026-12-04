# Project Handover — Playroom Multiplayer Gaming Platform

## 1. Deployed Backend Environment (Coolify)
- **Coolify Instance:** `https://coolify.kachakaran.tech`
- **Project:** `Playroom` (UUID: `6uln8jm5z72sp9c6lxdrlyjk`)
- **Database:** `playroom-postgres` (`postgres:16-alpine`, UUID: `vwlanu5k5y3ruierxej7c6s9`, private Docker network `coolify` on `oracle-2`)
- **API Application:** `playroom-api` (UUID: `cxppt7gyfuk0ap8lqyuyurw7`, built from `/apps/api/Dockerfile`)
- **Live Deployed API URL:** `https://playroom-api.141.148.214.132.sslip.io`
- **Health Endpoints:**
  - `GET /health` -> `200 OK` (`status: "ok"`)
  - `GET /ready` -> `200 OK` (`dependencies.database: "up"`)
  - `GET /docs` -> Swagger API documentation

> **Note on Custom Domain TLS:** `playroom-api.kachakaran.me` initially hit Cloudflare error `525` because Cloudflare proxying blocked Caddy's ACME HTTP-01/TLS-ALPN challenge on `oracle-2`. Switching Coolify `domains` to `https://playroom-api.141.148.214.132.sslip.io` enabled valid Let's Encrypt TLS & WebSockets (`wss://`) directly. If you prefer `playroom-api.kachakaran.me`, set that Cloudflare DNS record to DNS-only (or Full Strict with origin cert) and add it in Coolify.

## 2. Authentication & Test OTP Configuration
- **Current Environment Mode on Coolify:** `NODE_ENV=staging` with `ENABLE_TEST_OTP=true`.
  - Allows predictable testing OTP `123456` after calling `POST /auth/otp/request`.
  - Still enforces hourly OTP request rate limiting, resend cooldown, TTL expiry, attempt locking, and single-use consumption.
- **How to Disable Test OTP & Harden to Production:**
  1. In Coolify -> `playroom-api` -> Environment Variables:
     - Set `NODE_ENV=production`
     - Set `ENABLE_TEST_OTP=false` (even if omitted/true, `env.config.ts` and `AuthService` strictly force `enableTestOtp = false` whenever `NODE_ENV=production`)
     - Configure real SMTP credentials (`SMTP_HOST`, `SMTP_PORT`, `SMTP_SECURE`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM_EMAIL`, `SMTP_FROM_NAME`)
  2. Redeploy `playroom-api`.

## 3. Flutter Mobile App & Android Release Build
- **API Configuration:** `apps/mobile/lib/core/config/app_config.dart` points `API_BASE_URL` and `APP_DEEP_LINK_BASE` to `https://playroom-api.141.148.214.132.sslip.io` (still overridable via `--dart-define`).
- **Application ID & Version:**
  - `applicationId`: `com.playroom.playroom`
  - `versionName` / `versionCode`: `1.0.0` / `1` (`apps/mobile/pubspec.yaml`)
- **Theme System:**
  - Appearance: `System` / `Light` / `Dark` (`playroom.appearance`)
  - Accent Colors: `Royal Blue` (`#527FE8`), `Emerald` (`#279B78`), `Violet` (`#8666D9`), `Amber` (`#D69A36`), `Rose` (`#D66F83`) (`playroom.accent_color`)
  - Paper Styles: `Ivory Editorial`, `Graphite Press`, `Soft Clay` (`playroom.visual_theme`)
- **Android Build Commands:**
  ```bash
  cd apps/mobile
  flutter pub get
  flutter build apk --release
  flutter build appbundle --release
  ```
- **Build Output Paths:**
  - APK: `apps/mobile/build/app/outputs/flutter-apk/app-release.apk`
  - AAB: `apps/mobile/build/app/outputs/bundle/release/app-release.aab`
- **Signing Status:** `apps/mobile/android/app/build.gradle.kts` supports `apps/mobile/android/key.properties` when provided; because no production `.jks`/`.keystore` or passwords exist in the repository yet, current artifacts use the debug signing fallback. Add `android/key.properties` + your `.jks` keystore (both gitignored) and rebuild before Play Console upload.

## 4. Remaining Manual Actions
1. **Release Signing Keystore:** Provide/place `apps/mobile/android/key.properties` + `.jks` file and re-run `flutter build apk --release` & `flutter build appbundle --release` before Play Console upload.
2. **Google Play Console Internal Testing:** Upload the release-signed `.aab` to Google Play Console Internal Testing (`com.playroom.playroom`) using your Play Console account permissions.
3. **Production SMTP Cutover (when ready for public production):** Set real SMTP env vars + `NODE_ENV=production` + `ENABLE_TEST_OTP=false` in Coolify.
4. **Device Install Verification:** Sideload the APK on a physical Android device to confirm camera QR scanning and end-to-end UX on hardware.
