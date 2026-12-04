import { JwtService } from '@nestjs/jwt';
import { InMemoryPrismaService } from '../../../test/in-memory-prisma';
import type { PrismaService } from '../../database/prisma.service';
import { LeaderboardsService } from './leaderboards.service';

describe('LeaderboardsService', () => {
  let prisma: InMemoryPrismaService;
  let service: LeaderboardsService;

  beforeEach(() => {
    prisma = new InMemoryPrismaService();
    service = new LeaderboardsService(prisma as unknown as PrismaService, new JwtService({}));
  });

  it('orders by rating DESC, wins DESC, gamesPlayed ASC, excludes 0-game users and never exposes email', async () => {
    const u1 = await prisma.user.create({
      data: { email: 'secret1@example.com', displayName: 'Alice', avatarKey: 'default' },
    });
    const u2 = await prisma.user.create({
      data: { email: 'secret2@example.com', displayName: 'Bob', avatarKey: 'default' },
    });
    const u3 = await prisma.user.create({
      data: { email: 'secret3@example.com', displayName: 'Cara', avatarKey: 'default' },
    });
    const u4 = await prisma.user.create({
      data: { email: 'secret4@example.com', displayName: 'ZeroGames', avatarKey: 'default' },
    });

    await prisma.playerGameStats.create({
      data: {
        userId: u1.id,
        gameKey: 'tic-tac-toe',
        gamesPlayed: 6,
        wins: 3,
        losses: 3,
        draws: 0,
        rating: 1000,
        currentStreak: 0,
        bestStreak: 2,
      },
    });
    await prisma.playerGameStats.create({
      data: {
        userId: u2.id,
        gameKey: 'tic-tac-toe',
        gamesPlayed: 4,
        wins: 3,
        losses: 1,
        draws: 0,
        rating: 1000,
        currentStreak: 1,
        bestStreak: 2,
      },
    });
    await prisma.playerGameStats.create({
      data: {
        userId: u3.id,
        gameKey: 'tic-tac-toe',
        gamesPlayed: 5,
        wins: 4,
        losses: 1,
        draws: 0,
        rating: 1064,
        currentStreak: 4,
        bestStreak: 4,
      },
    });
    await prisma.playerGameStats.create({
      data: {
        userId: u4.id,
        gameKey: 'tic-tac-toe',
        gamesPlayed: 0,
        wins: 0,
        losses: 0,
        draws: 0,
        rating: 1000,
        currentStreak: 0,
        bestStreak: 0,
      },
    });

    const page = await service.getLeaderboard({
      boardKey: 'global',
      page: 1,
      limit: 10,
      currentUserId: String(u1.id),
    });

    expect(page.total).toBe(3);
    expect(page.items.map((i) => i.displayName)).toEqual(['Cara', 'Bob', 'Alice']);
    expect(page.items.map((i) => i.rank)).toEqual([1, 2, 3]);
    expect(page.myEntry?.rank).toBe(3);
    expect(page.myEntry?.isCurrentUser).toBe(true);
    expect(page.items[1].provisional).toBe(true); // Bob has 4 games
    expect(page.items[0].provisional).toBe(false); // Cara has 5 games
    expect(JSON.stringify(page)).not.toContain('secret');
  });
});
