# Production Readiness Phase 1 — Repository Audit Report

## 1. Existing Architecture & Test Baseline
- **Monorepo Layout:** `apps/api` (NestJS 11 + Prisma 6 + PostgreSQL + Socket.IO 4.8) and `apps/mobile` (Flutter 3.44.8 + Riverpod + GoRouter + Dio + `socket_io_client`).
- **Backend Verification:**
  - `npm test`: `9/9` suites (`21/21` unit tests) passed.
  - `npm run test:e2e`: `7/7` suites (`9/9` E2E tests) passed.
  - `apps/api/Dockerfile` is multi-stage (`node:22-alpine`), non-root (`USER node`), exposes port `3000`, and includes `HEALTHCHECK` against `/health`.
- **Flutter Verification:**
  - `flutter analyze`: `No issues found!`.
  - `flutter test`: `31/31` unit, widget, responsive/a11y, and cross-OS golden tests passed.

## 2. Critical Gaps Found for Production & Internal Testing
1. **Android `INTERNET` permission missing in Release Manifest (`apps/mobile/android/app/src/main/AndroidManifest.xml`)**:
   - Currently only declares `CAMERA`. Without `<uses-permission android:name="android.permission.INTERNET" />`, a release APK cannot reach remote HTTPS/WSS APIs on real Android devices.
2. **Android Release Signing Config (`apps/mobile/android/app/build.gradle.kts`)**:
   - Currently signs `release` with `signingConfigs.getByName("debug")`. Needs safe `key.properties` / keystore integration (using user-provided or documented release signing config without inventing insecure keys).
3. **Hardcoded Localhost/Emulator Fallback (`apps/mobile/lib/core/config/app_config.dart`)**:
   - Currently defaults `apiBaseUrl` to `http://localhost:3000` (web) and `http://10.0.2.2:3000` (mobile) unless `--dart-define=API_BASE_URL=...` is passed. Needs deployed Coolify API URL configured for production builds and release validation.
4. **Selectable 5-Accent Palette System (Phase 3)**:
   - Currently themes (`Ivory Editorial`, `Graphite Press`, `Soft Clay`) have fixed accents rather than independent user-selectable Accent Colors (`Royal Blue #527FE8`, `Emerald #279B78`, `Violet #8666D9`, `Amber #D69A36`, `Rose #D66F83`) persisted cleanly alongside Light/Dark/System appearance.
   - `AppThemeBuilder` also needs explicit styling for `Switch`, `Checkbox`, `Radio`, `Slider`, `ProgressIndicator`, and text selection tokens.
5. **Safe Static Testing OTP `123456` (Phase 6)**:
   - `AuthService.requestOtp` / `verifyOtp` always generate random 6-digit codes and hash them. There is not yet a guarded, explicitly enabled non-production static test OTP (`123456`) with strict rejection when `NODE_ENV=production`.
6. **Coolify Backend Deployment (Phase 5)**:
   - Inspected `coolify.kachakaran.tech` via API: no Playroom/Multiplayer project or service exists yet; servers (`main`, `aws-3`, `oracle-2`, `oracle-3`) and `mail-forge` / `database` projects are present. Ready to provision/deploy cleanly under Coolify.
7. **Missing Handover Docs (Phase 11)**:
   - `HANDOVER.md`, `CHECKLIST.md`, `BUGS.md`, `ROADMAP.md`, `DIFFS.md`, `ENV.template.md`, `DEPENDENCIES.md` will be authored/updated after verification.
