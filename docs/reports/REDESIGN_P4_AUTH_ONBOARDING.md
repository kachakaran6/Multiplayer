# Redesign Phase 4 — Authentication, Splash & Onboarding Screens

## Summary
Implemented editorial paper & tactile 3D designs for onboarding and passwordless email verification while keeping immediate guest play unbroken:

- **Splash Screen** (`apps/mobile/lib/features/onboarding/presentation/splash_screen.dart`, route `/splash`):
  - Editorial stationery emblem plate (`X | O`) inside a framed paper surface with `PaperGrainOverlay` and colophon subtitle, plus immediate entry button.
- **Onboarding Guide** (`apps/mobile/lib/features/onboarding/presentation/onboarding_screen.dart`, route `/onboarding`):
  - Non-blocking 3-folio tabletop guide (`01 / 03` Guest play, `02 / 03` Table codes & QR invitations, `03 / 03` Passwordless player ledger), reachable from Settings (`Playroom guide`) without obstructing first-launch guest play.
- **Sign-In Screen** (`apps/mobile/lib/features/auth/presentation/sign_in_screen.dart`):
  - Typographic hierarchy with `PLAYER ACCOUNT` eyebrow, display heading, editorial rule divider, raised card enclosing the recessed email input well, tactile `primary` `"Send verification code"` button, and `outline` `"Continue as guest instead"` action.
- **OTP Verification Screen** (`apps/mobile/lib/features/auth/presentation/otp_verify_screen.dart`):
  - `VERIFICATION PASS` header, stamped 6-digit letterpress `AppOtpInput`, tabular numeric expiry timer, `primary` verify button, and `outline` resend action.

## Verification
- Added `apps/mobile/test/auth_onboarding_test.dart` covering Splash & Onboarding across themes at 360x640 narrow layout and Settings navigation to `/onboarding`.
- `flutter analyze`: `No issues found!`.
- `flutter test`: `29/29` tests passing cleanly.
