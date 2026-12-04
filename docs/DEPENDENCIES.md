# Project Dependencies Inventory (`DEPENDENCIES.md`)

All dependency versions remain unchanged and pinned cleanly via `package-lock.json` and `pubspec.lock`.

## Backend (`apps/api/package.json` — Node 22)
- `@nestjs/common`, `@nestjs/core`, `@nestjs/platform-express`, `@nestjs/platform-socket.io`, `@nestjs/websockets` (`^11.0.0`): REST & Socket.IO framework
- `@nestjs/jwt` (`^11.0.0`): JWT signing & verification
- `@nestjs/throttler` (`^6.0.0`): HTTP rate limiting
- `@nestjs/swagger` (`^11.0.0`): OpenAPI `/docs` generation
- `@prisma/client` & `prisma` (`^6.0.0`): PostgreSQL ORM & migrations
- `class-validator` (`^0.14.1`), `class-transformer` (`^0.5.1`): Strict DTO validation (`whitelist: true`, `forbidNonWhitelisted: true`)
- `helmet` (`^8.0.0`): Security headers
- `nodemailer` (`^10.6.3`): SMTP email OTP transport
- `socket.io` (`^4.8.1`): Realtime room & move broadcast engine

## Mobile (`apps/mobile/pubspec.yaml` — Flutter 3.44.8 / Dart 3.12.2)
- `flutter_riverpod` (`^3.5.0`): State & dependency injection
- `go_router` (`^18.1.5`): Declarative navigation & deep-link routing
- `shared_preferences` (`^2.5.6`): Persistent local theme mode, accent color, paper style & feedback preferences
- `flutter_secure_storage` (`^11.2.0`): Encrypted storage for session & refresh tokens
- `dio` (`^5.11.1`): REST HTTP client with automatic JWT refresh interceptor
- `socket_io_client` (`^3.1.6`): Realtime two-player board synchronization
- `qr_flutter` (`^4.1.0`): Client-side QR code rendering
- `mobile_scanner` (`^7.5.0`): Native camera QR code scanning
- `app_links` (`^7.2.2`): Deep link handling (`playroom://join/...`, `https://.../join/...`)
- `share_plus` (`^13.3.1`): Native OS share sheet for table invites
- `uuid` (`^4.6.0`): Idempotency key generation for moves
