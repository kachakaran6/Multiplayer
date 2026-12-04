# Production & Testing Readiness — Summary of Changes (`DIFFS.md`)

- **Theme Modes & 5 Accent Colors (`apps/mobile`)**:
  - `lib/core/theme/app_theme_models.dart`: Added `AppAccentColor` enum (`royalBlue`, `emerald`, `violet`, `amber`, `rose`) with light/dark calibrated ink pairs and complementary Player O mark colors.
  - `lib/core/theme/theme_palettes.dart`: Extended `ThemePalettes.resolve(...)` to apply any `AppAccentColor` over Ivory Editorial, Graphite Press, and Soft Clay stationery palettes.
  - `lib/core/theme/theme_controller.dart`: Persisted `playroom.accent_color` via `SharedPreferences`.
  - `lib/core/theme/app_theme_builder.dart` & `lib/app/app.dart`: Wired active `accentColor` into `ThemeData`, `Switch`, `Checkbox`, `Radio`, `Slider`, `ProgressIndicator`, `TextSelection`, `Dialog`, `BottomSheet`, `PopupMenu`, and `DropdownMenu`.
  - `lib/core/widgets/app_button.dart`, `game_widgets.dart`, `player_widgets.dart`: Luminance-aware foreground contrast & `48x48` icon keycap fix.
  - `lib/features/settings/presentation/settings_screen.dart` & `component_gallery_screen.dart`: Added Appearance selector (`System`/`Light`/`Dark`), 5 interactive Accent Color swatches, and determinate live preview.
- **Backend Safe Test OTP & Coolify Production Boot (`apps/api`)**:
  - `src/config/env.config.ts`: Added `enableTestOtp` (`nodeEnv !== 'production' && ENABLE_TEST_OTP === 'true'`) and `testOtpCode = '123456'`.
  - `src/modules/auth/auth.service.ts` & `auth.service.spec.ts`: Guarded static test OTP verification strictly to non-production; added unit tests proving `NODE_ENV=production` rejects `123456`.
  - `prisma/migrations/20261204000000_init/migration.sql`: Fixed UTF-8 BOM and SQL comment header for Postgres initialization.
  - `Dockerfile` & `package.json`: Fixed compiled entrypoint (`dist/src/main`), added idempotent `prisma migrate deploy`, and added `curl` for Coolify container health checks.
- **Mobile Production Endpoint & Android Config (`apps/mobile`)**:
  - `lib/core/config/app_config.dart`: Defaulted `API_BASE_URL` & `APP_DEEP_LINK_BASE` to live HTTPS endpoint `https://playroom-api.141.148.214.132.sslip.io`.
  - `android/app/src/main/AndroidManifest.xml`: Added `android.permission.INTERNET`.
  - `android/app/build.gradle.kts`: Added safe `key.properties` release signing configuration.
