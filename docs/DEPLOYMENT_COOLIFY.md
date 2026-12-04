# Docker and Coolify deployment guide

## Target
NestJS API deployed as a Docker service through Coolify. PostgreSQL is persistent and private. Flutter app connects over HTTPS/WSS.

## Local development
Provide:
- `apps/api/Dockerfile` (multi-stage, non-root runtime).
- `docker-compose.yml` for API + PostgreSQL.
- `.env.example` with placeholders only.
- Health and readiness endpoints.
- Database migration command and documented startup order.

Local commands should be documented and verified, for example:
```bash
docker compose up -d --build
docker compose logs -f api
docker compose exec api npm run migration:deploy
docker compose down
```
Use the actual package scripts chosen by the implementation. Do not leave invented script names in the final docs.

## Coolify setup
1. Create a PostgreSQL service/database with persistent volume.
2. Keep database on private internal network; do not publish its port publicly by default.
3. Create API application from Git repository or Dockerfile.
4. Configure build context and Dockerfile path accurately.
5. Attach API to database's private network.
6. Add production environment variables in Coolify.
7. Configure public API domain and enable TLS.
8. Set health check path to `/health` and readiness path to `/ready` if supported.
9. Run migrations as a controlled deployment step before serving traffic.
10. Verify REST and WebSocket connections through the proxy.
11. Configure database backups and test restore.
12. Configure logs, resource limits and restart policy.
13. Document rollback to previous image/deployment.

## Production environment variables
- `NODE_ENV=production`
- `PORT`
- `DATABASE_URL`
- `JWT_ACCESS_SECRET`
- `JWT_REFRESH_SECRET`
- `SMTP_HOST`
- `SMTP_PORT`
- `SMTP_SECURE`
- `SMTP_USER`
- `SMTP_PASS`
- `SMTP_FROM_EMAIL`
- `SMTP_FROM_NAME`
- `APP_DEEP_LINK_BASE`
- `CORS_ORIGINS` (if required)
- `LOG_LEVEL`

Do not put secrets in Dockerfile, GitHub Actions logs, Flutter assets, or committed `.env` files.

## WebSocket proxy
- Confirm WebSocket upgrade support through Coolify's proxy.
- Use WSS in production.
- Test connect, join, move, disconnect, reconnect and timeout through the public domain.
- Ensure proxy idle timeout is compatible with Socket.IO heartbeat settings.

## Database operations
- Enable automated backups.
- Define retention.
- Test restore to a separate database.
- Use migrations that are backward-compatible where practical.
- Never run destructive migrations without a backup and rollback plan.

## Release checklist
- [ ] HTTPS and WSS work.
- [ ] API health and readiness pass.
- [ ] Database is private and persistent.
- [ ] Migrations applied.
- [ ] SMTP test email delivered.
- [ ] OTP rate limits work.
- [ ] WebSocket lifecycle works through proxy.
- [ ] Backup exists and restore tested.
- [ ] Secrets not present in repository or image.
- [ ] Rollback procedure documented.
