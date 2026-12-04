import { InMemoryPrismaService } from '../../../test/in-memory-prisma';
import type { SessionActor } from '../../common/auth/auth.types';
import { AppLoggerService } from '../../common/logger/app-logger.service';
import type { PrismaService } from '../../database/prisma.service';
import { RoomsService } from '../rooms/rooms.service';
import { MatchesService } from './matches.service';

describe('MatchesService', () => {
  let prisma: InMemoryPrismaService;
  let roomsService: RoomsService;
  let matchesService: MatchesService;
  let host: SessionActor;
  let guest: SessionActor;

  beforeEach(async () => {
    prisma = new InMemoryPrismaService();
    const logger = new AppLoggerService();
    roomsService = new RoomsService(prisma as unknown as PrismaService, logger);
    matchesService = new MatchesService(prisma as unknown as PrismaService, logger);

    const g1 = await prisma.guestIdentity.create({
      data: {
        guestTokenHash: 'x1',
        displayName: 'Host',
        avatarKey: 'guest',
        expiresAt: new Date(Date.now() + 86400_000),
      },
    });
    const g2 = await prisma.guestIdentity.create({
      data: {
        guestTokenHash: 'x2',
        displayName: 'Guest',
        avatarKey: 'guest',
        expiresAt: new Date(Date.now() + 86400_000),
      },
    });

    host = { actorType: 'guest', id: String(g1.id), displayName: 'Host', avatarKey: 'guest' };
    guest = { actorType: 'guest', id: String(g2.id), displayName: 'Guest', avatarKey: 'guest' };
  });

  it('commits valid moves, deduplicates idempotent retries, rejects illegal moves, and handles rematch', async () => {
    const created = await roomsService.createRoom(host, {});
    const joined = await roomsService.joinRoom(guest, { code: created.code });
    const matchId = joined.activeMatchId!;

    // Out-of-turn rejected
    const outOfTurn = await matchesService.submitMove(guest, {
      matchId,
      cellIndex: 0,
      expectedMoveNumber: 0,
      idempotencyKey: 'k0',
    });
    expect(outOfTurn.accepted).toBe(false);
    expect(outOfTurn.code).toBe('NOT_YOUR_TURN');

    // Valid X move
    const move1 = await matchesService.submitMove(host, {
      matchId,
      cellIndex: 0,
      expectedMoveNumber: 0,
      idempotencyKey: 'k1',
    });
    expect(move1.accepted).toBe(true);
    expect(move1.match.state.version).toBe(1);

    // Idempotent retry of k1 returns cleanly without double move
    const retry = await matchesService.submitMove(host, {
      matchId,
      cellIndex: 0,
      expectedMoveNumber: 0,
      idempotencyKey: 'k1',
    });
    expect(retry.accepted).toBe(true);
    expect(retry.idempotentReplay).toBe(true);
    expect(retry.match.state.version).toBe(1);

    // Play to X win: O(3), X(1), O(4), X(2)
    await matchesService.submitMove(guest, {
      matchId,
      cellIndex: 3,
      expectedMoveNumber: 1,
      idempotencyKey: 'k2',
    });
    await matchesService.submitMove(host, {
      matchId,
      cellIndex: 1,
      expectedMoveNumber: 2,
      idempotencyKey: 'k3',
    });
    await matchesService.submitMove(guest, {
      matchId,
      cellIndex: 4,
      expectedMoveNumber: 3,
      idempotencyKey: 'k4',
    });
    const winMove = await matchesService.submitMove(host, {
      matchId,
      cellIndex: 2,
      expectedMoveNumber: 4,
      idempotencyKey: 'k5',
    });

    expect(winMove.match.state.status).toBe('COMPLETED');
    expect(winMove.match.state.outcome).toBe('X_WIN');
    expect(winMove.match.state.winningLine).toEqual([0, 1, 2]);

    // Rematch requires both players
    const r1 = await matchesService.requestRematch(host, matchId);
    expect(r1.rematchStarted).toBe(false);
    const r2 = await matchesService.requestRematch(guest, matchId);
    expect(r2.rematchStarted).toBe(true);
    expect(r2.match?.matchId).not.toBe(matchId);
    expect(r2.match?.state.version).toBe(0);
  });
});
