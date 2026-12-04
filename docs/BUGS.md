# Bugs Found & Resolved During Production Readiness

| ID | Area | Issue | Resolution | Status |
|---|---|---|---|---|
| BUG-001 | Android Release | `AndroidManifest.xml` lacked `INTERNET` permission, blocking release-mode API calls on real Android devices | Added `<uses-permission android:name="android.permission.INTERNET"/>` and updated app label to `Playroom` | Resolved |
| BUG-002 | Coolify / Prisma | Initial migration `20261204000000_init/migration.sql` contained a UTF-8 BOM (`\uFEFF`), failing PostgreSQL execution (`P3018`) | Stripped BOM (`EF BB BF`) and added safe failed-migration recovery fallback in `Dockerfile` | Resolved |
| BUG-003 | Coolify Docker | `apps/api/Dockerfile` and `package.json` `start:prod` referenced `node dist/main` while TypeScript emitted `dist/src/main.js` | Updated both to `dist/src/main` and added `curl` alongside `openssl` in Alpine image | Resolved |
| BUG-004 | TLS / Cloudflare | `playroom-api.kachakaran.me` hit Cloudflare error `525` during ACME TLS challenge while proxied | Switched live deployment domain to `https://playroom-api.141.148.214.132.sslip.io` with direct Let's Encrypt TLS/WSS | Resolved |
| BUG-005 | Flutter UI | `AppIconButton` stretched horizontally inside `Wrap` containers when `constraints` used only `minWidth: 48` | Fixed `AnimatedContainer` dimensions to `width: 48, height: 48` | Resolved |
| BUG-006 | Release Signing | No release `.jks` keystore or `key.properties` in repository | Wired `key.properties` loader in `build.gradle.kts`; release signing awaits owner keystore | Pending Owner Keystore |
