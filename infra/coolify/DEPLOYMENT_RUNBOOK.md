# Coolify Deployment Runbook

## 1. PostgreSQL Service
1. Provision a PostgreSQL 16 service in Coolify with a persistent volume.
2. Keep the PostgreSQL service on Coolify's private internal network; do **not** expose port 5432 publicly.
3. Configure automated scheduled backups (`pg_dump` / Coolify backup schedule) with retention and verify a restore into a scratch database before going live.

## 2. API Service (`apps/api/Dockerfile`)
1. Create a Dockerfile-based application pointing to this repository:
   - **Build Context:** `/apps/api`
   - **Dockerfile Location:** `Dockerfile`
   - **Port:** `3000`
2. Attach the API service to the same private network as PostgreSQL.
3. Set production environment variables in Coolify Secrets (never commit `.env`):
   - `APP_NAME=Playroom`
   - `NODE_ENV=production`
   - `PORT=3000`
   - `DATABASE_URL=<private_postgres_url>`
   - `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`, `GUEST_TOKEN_SECRET` (strong 32+ byte random secrets)
   - `SMTP_HOST`, `SMTP_PORT`, `SMTP_SECURE`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM_EMAIL`, `SMTP_FROM_NAME`
   - `APP_DEEP_LINK_BASE=https://<your-domain>/join`
   - `APP_CUSTOM_SCHEME=playroom://join`
   - `CORS_ORIGINS=https://<your-domain>`
4. Configure Coolify Healthcheck:
   - **Path:** `/health` (liveness) and verify `/ready` returns `200` after migrations.
5. Run database migrations before serving traffic:
   ```bash
   npx prisma migrate deploy
   ```

## 3. Reverse Proxy & WebSockets
1. Configure custom domain with TLS (HTTPS/WSS) in Coolify's proxy (Traefik/Caddy).
2. Ensure WebSocket upgrades (`Upgrade` / `Connection` headers) are enabled and proxy idle read timeout exceeds Socket.IO's `pingInterval` + `pingTimeout` (20s + 10s = 30s; recommend >= 60s proxy timeout).
3. Smoke-test `/health`, `/ready`, `/docs`, OTP email delivery, room join, and live Socket.IO gameplay over `wss://`.

## 4. Backup, Restore & Rollback
- **Manual backup:**
  ```bash
  pg_dump "$DATABASE_URL" --format=custom --file=backup_$(date +%Y%m%d_%H%M%S).dump
  ```
- **Restore verification (to scratch DB):**
  ```bash
  pg_restore --clean --if-exists --dbname="$SCRATCH_DATABASE_URL" backup.dump
  ```
- **Rollback:**
  1. In Coolify Deployments, redeploy the previous known-good commit/image tag.
  2. Never apply destructive down-migrations in production without a verified backup.
