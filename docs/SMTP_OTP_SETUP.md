# SMTP and Email OTP setup

## Required environment variables

```dotenv
# SMTP
SMTP_HOST=
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=
SMTP_PASS=
SMTP_FROM_EMAIL=
SMTP_FROM_NAME=

# Auth
OTP_TTL_SECONDS=300
OTP_RESEND_COOLDOWN_SECONDS=60
OTP_MAX_ATTEMPTS=5
OTP_MAX_REQUESTS_PER_HOUR=5
JWT_ACCESS_SECRET=
JWT_ACCESS_TTL=15m
JWT_REFRESH_SECRET=
JWT_REFRESH_TTL=30d
```

Use the SMTP provider's actual values. Port 465 normally uses implicit TLS (`SMTP_SECURE=true`); port 587 commonly uses STARTTLS (`SMTP_SECURE=false` with STARTTLS enabled by the mail library). Confirm the provider's documentation. Never guess SMTP values.

## Flow
1. User enters email.
2. Backend normalizes email and applies request rate limits.
3. Backend generates a cryptographically secure numeric OTP.
4. Backend stores a keyed/slow hash of the OTP with purpose and expiry.
5. Backend sends the OTP using SMTP.
6. User enters OTP.
7. Backend checks expiry, attempts, purpose, hash and one-time-use status.
8. Backend consumes challenge atomically.
9. Backend creates or loads user and issues access/refresh tokens.
10. Mobile stores tokens in secure storage.

## Security requirements
- OTP is never returned in API response.
- OTP is never logged.
- OTP is one-time and expires quickly.
- Resend invalidates or supersedes previous challenge.
- Verification attempts are limited.
- Use constant-time comparison where appropriate.
- Avoid account enumeration through response differences.
- Do not store SMTP password in source control, Docker image, mobile app, or client environment.
- Production SMTP credentials are entered into Coolify secrets/environment configuration.
- Provide `.env.example` with empty values only.

## Email template
Subject: `Your verification code`
Body must include:
- Product name.
- OTP in large readable type.
- Expiry time (e.g. 5 minutes).
- "If you did not request this, you can ignore this email."
- No marketing content.
- Responsive HTML and plain-text alternative.

## Testing
- Unit tests for generation, hashing, expiry, attempt count and one-time use.
- Integration test with a local SMTP test server in development.
- Staging smoke test with real configured SMTP.
- Verify resend cooldown and rate limits.
- Verify logs contain no OTP or credentials.

## Predictable Static Test OTP (`123456`) for Staging / QA
For deterministic automated and internal QA testing in non-production environments:
- Set `NODE_ENV=staging` (any value other than `production`) and `ENABLE_TEST_OTP=true`.
- Requests still execute rate limiting, challenge creation, expiry (`OTP_TTL_SECONDS`), max attempts, and atomic consumption, and still attempt SMTP delivery if `SMTP_HOST` is set.
- Verification accepts `123456` **only** when `NODE_ENV !== 'production'` and `ENABLE_TEST_OTP=true`.
- **Production protection:** When `NODE_ENV=production`, `enableTestOtp` is forced `false` regardless of `ENABLE_TEST_OTP`, so `123456` is always rejected (verified by automated tests in `auth.service.spec.ts`).
- To disable test OTP, unset `ENABLE_TEST_OTP` or set `ENABLE_TEST_OTP=false` (or run with `NODE_ENV=production`).
