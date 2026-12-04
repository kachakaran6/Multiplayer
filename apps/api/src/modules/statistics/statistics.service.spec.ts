import { InMemoryPrismaService } from '../../../test/in-memory-prisma';
import type { PrismaService } from '../../database/prisma.service';
import { StatisticsService } from './statistics.service';

describe('StatisticsService', () => {
  let prisma: InMemoryPrismaService;
  let service: StatisticsService;

  beforeEach(() => {
    prisma = new InMemoryPrismaService();
    service = new StatisticsService(prisma as unknown as PrismaService);
  });

  it('aggregates ranked match stats idempotently and excludes casual guest matches', async () => {
    const u1 = await prisma.user.create({
      data: { email: 'a@example.com', displayName: 'Alice', avatarKey: 'default' },
    });
    const u2 = await prisma.user.create({
      data: { email: 'b@example.com', displayName: 'Bob', avatarKey: 'default' },
    });

    // Casual match (isRanked = false) must not mutate permanent ranked stats
    await service.onMatchCompleted(prisma, {
      matchId: 'm-casual',
      gameKey: 'tic-tac-toe',
      isRanked: false,
      playerXUserId: String(u1.id),
      playerOUserId: null,
      winnerUserId: String(u1.id),
      result: 'X_WIN',
    });

    const initial = await service.getTicTacToeStats(String(u1.id));
    expect(initial.gamesPlayed).toBe(0);
    expect(initial.rating).toBe(1000);

    // Ranked win for u1
    await service.onMatchCompleted(prisma, {
      matchId: 'm-ranked-1',
      gameKey: 'tic-tac-toe',
      isRanked: true,
      playerXUserId: String(u1.id),
      playerOUserId: String(u2.id),
      winnerUserId: String(u1.id),
      result: 'X_WIN',
    });

    // Duplicate call for same matchId is idempotent
    await service.onMatchCompleted(prisma, {
      matchId: 'm-ranked-1',
      gameKey: 'tic-tac-toe',
      isRanked: true,
      playerXUserId: String(u1.id),
      playerOUserId: String(u2.id),
      winnerUserId: String(u1.id),
      result: 'X_WIN',
    });

    const stats1 = await service.getTicTacToeStats(String(u1.id));
    const stats2 = await service.getTicTacToeStats(String(u2.id));
    expect(stats1.gamesPlayed).toBe(1);
    expect(stats1.wins).toBe(1);
    expect(stats1.currentStreak).toBe(1);
    expect(stats1.rating).toBe(1016);
    expect(stats2.gamesPlayed).toBe(1);
    expect(stats2.losses).toBe(1);
    expect(stats2.rating).toBe(984);

    // Draw resets win streak and keeps balanced rating
    await service.onMatchCompleted(prisma, {
      matchId: 'm-ranked-2',
      gameKey: 'tic-tac-toe',
      isRanked: true,
      playerXUserId: String(u1.id),
      playerOUserId: String(u2.id),
      winnerUserId: null,
      result: 'DRAW',
    });

    const afterDraw1 = await service.getTicTacToeStats(String(u1.id));
    expect(afterDraw1.gamesPlayed).toBe(2);
    expect(afterDraw1.draws).toBe(1);
    expect(afterDraw1.currentStreak).toBe(0);
    expect(afterDraw1.bestStreak).toBe(1);
  });
});
