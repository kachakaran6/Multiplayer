# Keep-working prompt for Antigravity

Continue working on this repository from its actual current state. Do not restart the project or repeat completed work.

1. Read `README_FIRST.md`, `MASTER_SPEC.md`, `docs/PHASE_PLAN.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/QUALITY_GATES.md`, and the latest audit/report files.
2. Inspect Git status, recent commits, current code, and test results.
3. Determine the earliest incomplete or failing phase. Work only on that phase unless a prerequisite blocker must be fixed.
4. Preserve all verified working functionality. Do not rewrite unrelated modules or replace architecture without a written reason.
5. Make a concrete checklist, implement the smallest coherent set of changes, and keep the project runnable.
6. Run actual formatting, static analysis, unit/integration tests and builds relevant to the changes.
7. For UI changes, inspect screenshots on real/emulated device sizes and all six theme/mode combinations. Fix generic, inconsistent or low-quality UI.
8. For backend changes, test authorization, validation, errors, transactions, rate limits and realtime behavior as relevant.
9. Update `docs/IMPLEMENTATION_STATUS.md` and create/update a dated phase report with exact evidence.
10. If blocked, explain the exact blocker and the next action. Do not silently skip it or mark it complete.

Strict product constraints:
- V1 contains Tic Tac Toe only.
- Guest play is fully usable without registration.
- Registered login uses email OTP delivered by configurable SMTP; secrets stay outside Git.
- Room join works by short code and QR/deep link.
- Flutter + NestJS + PostgreSQL + JWT + Socket.IO.
- Three themes: Minimalist, Chunky 3D, Aurora; each supports light and dark.
- Future games must reuse the same design system and platform patterns.
- Docker and Coolify deployment are required.
- Prioritize speed, elegant UX, reliability and measurable quality over adding features.

At the end, report:
- Current phase and status.
- What changed (files/modules).
- Commands actually run and exact outcomes.
- Tests/builds passed and failed.
- Screenshots/evidence paths.
- Remaining issues and risks.
- The single next recommended task.
Do not say "everything is complete" unless every applicable quality gate has evidence.
