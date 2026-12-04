# Quality gates and definition of done

## Every phase
- [ ] Code formatted.
- [ ] Static analysis/lint passes.
- [ ] Unit tests pass.
- [ ] Relevant integration tests pass.
- [ ] No secrets or credentials committed.
- [ ] App/API still starts from documented commands.
- [ ] Documentation and implementation status updated.
- [ ] No unrelated regressions.

## Flutter gates
- [ ] `flutter analyze` clean (or documented pre-existing warnings).
- [ ] `flutter test` passes.
- [ ] Release build succeeds.
- [ ] All six theme/mode combinations checked.
- [ ] Small and large screen layouts checked.
- [ ] Keyboard, safe areas, system text scaling checked.
- [ ] Loading, empty, error, offline and success states checked.
- [ ] No overflow or clipped text.
- [ ] No repeated socket listeners.
- [ ] Profile/release performance measured on physical device.

## Backend gates
- [ ] Lint and type checks pass.
- [ ] Unit and integration tests pass.
- [ ] DTO validation and authorization tests pass.
- [ ] OTP expiry/reuse/rate-limit tests pass.
- [ ] Room race-condition tests pass.
- [ ] Illegal move/out-of-turn/stale move tests pass.
- [ ] Reconnect and idempotency tests pass.
- [ ] Rating updates are transactional and idempotent.
- [ ] `/health` and `/ready` work.
- [ ] OpenAPI docs match implementation.

## Multiplayer manual QA
- [ ] Device A creates room as guest.
- [ ] Device B joins by code as guest.
- [ ] Device A creates another room and Device B joins by QR.
- [ ] Both players see identical state.
- [ ] Out-of-turn move is rejected.
- [ ] Occupied cell move is rejected.
- [ ] Win path works in all directions.
- [ ] Draw path works.
- [ ] One player backgrounds app and reconnects.
- [ ] Network interruption and recovery tested.
- [ ] Room full/expired/cancelled states tested.
- [ ] Rematch requires both players and starts clean board.

## Visual review
Review every core screen in all six theme/mode combinations:
- Home.
- Create room.
- Join code.
- QR scan.
- Waiting room.
- Gameplay.
- Result.
- OTP request and verification.
- Profile.
- Statistics.
- Leaderboard.
- Settings.

Capture screenshots. Review typography, spacing, hierarchy, contrast, component consistency, loading states and motion. Do not accept "it compiles" as visual approval.

## Evidence-based reporting
For each gate report:
- Command or test performed.
- Actual result.
- Evidence path/log.
- Pass/fail/blocked.
- Known limitation.
Never claim complete based only on code inspection.
