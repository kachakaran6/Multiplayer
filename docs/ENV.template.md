# Environment Variables Template (`ENV.template.md`)

> Never commit actual secrets or passwords. Set secrets directly in Coolify's Environment Variables panel.

## Backend (`apps/api`)

| Variable | Required | Example / Default | Purpose |
|---|---|---|---|
| `APP_NAME` | Yes | `Playroom` | Brand name rendered in emails, Swagger & logs |
| `NODE_ENV` | Yes | `production` (live) / `staging` (QA) | Runtime mode (`production` strictly disables static test OTP) |
| `PORT` | Yes | `3000` | Internal container HTTP/WebSocket listen port |
| `DATABASE_URL` | Yes | Private Postgres URL | PostgreSQL 16 connection string for Prisma |
| `JWT_ACCESS_SECRET` | Yes | 32+ byte random hex | Signs short-lived access JWTs and HMAC OTP/room hashes |
| `JWT_ACCESS_TTL` | No | `15m` | Access token lifetime |
| `JWT_REFRESH_SECRET` | Yes | 32+ byte random hex | Signs rotating refresh tokens |
| `JWT_REFRESH_TTL` | No | `30d` | Refresh token lifetime |
| `GUEST_TOKEN_SECRET` | Yes | 32+ byte random hex | Hashes/validates opaque guest tokens |
| `ENABLE_TEST_OTP` | No | `false` (`true` for QA/staging only) | Enables static OTP `123456` only when `NODE_ENV != production` |
| `OTP_TTL_SECONDS` | No | `300` | OTP expiry window |
| `OTP_RESEND_COOLDOWN_SECONDS` | No | `60` | Minimum delay between OTP requests |
| `OTP_MAX_ATTEMPTS` | No | `5` | Verification attempts before locking challenge |
| `OTP_MAX_REQUESTS_PER_HOUR` | No | `5` | Hourly OTP rate cap per email |
| `ROOM_TTL_SECONDS` | No | `1800` | Room expiry window before cleanup |
| `APP_DEEP_LINK_BASE` | Yes | `https://playroom-api.141.148.214.132.sslip.io/join` | HTTPS deep-link prefix embedded in invites/QR |
| `APP_CUSTOM_SCHEME` | Yes | `playroom://join` | Native Android/iOS custom URL scheme |
| `CORS_ORIGINS` | Yes | Comma-separated origins | Allowed browser origins for REST & Socket.IO |
| `LOG_LEVEL` | No | `info` | Structured logger verbosity |
| `SMTP_HOST` | Prod Yes | Provider SMTP host | SMTP server hostname (required when `NODE_ENV=production`) |
| `SMTP_PORT` | Prod Yes | `587` or `465` | SMTP TCP port |
| `SMTP_SECURE` | No | `false` (587 STARTTLS) / `true` (465 TLS) | Implicit TLS toggle |
| `SMTP_USER` | Prod Yes | SMTP username | SMTP auth user |
| `SMTP_PASS` | Prod Yes | SMTP secret | SMTP password / API token |
| `SMTP_FROM_EMAIL` | Prod Yes | Verified sender email | Mail `From` address |
| `SMTP_FROM_NAME` | No | `Playroom` | Mail `From` display name |

## Mobile Build-Time Defines (`apps/mobile`)

| `--dart-define` Key | Default | Purpose |
|---|---|---|
| `APP_NAME` | `Playroom` | Centralized UI product title |
| `API_BASE_URL` | `https://playroom-api.141.148.214.132.sslip.io` | REST & Socket.IO server URL |
| `APP_DEEP_LINK_BASE` | `https://playroom-api.141.148.214.132.sslip.io/join` | Invite link prefix |
| `APP_CUSTOM_SCHEME` | `playroom://join` | Custom URI scheme |
