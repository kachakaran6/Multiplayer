import { Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import type { JwtAccessPayload } from '../../common/auth/auth.types';
import { loadEnvConfig } from '../../config/env.config';
import { PrismaService } from '../../database/prisma.service';

export interface LeaderboardEntryView {
  rank: number;
  userId: string;
  displayName: string;
  avatarKey: string;
  rating: number;
  gamesPlayed: number;
  wins: number;
  losses: number;
  draws: number;
  provisional: boolean;
  isCurrentUser: boolean;
}

export interface LeaderboardPageView {
  boardKey: 'global' | 'tic-tac-toe';
  scopeNote: string;
  items: LeaderboardEntryView[];
  myEntry: LeaderboardEntryView | null;
  page: number;
  limit: number;
  total: number;
}

@Injectable()
export class LeaderboardsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
  ) {}

  async extractOptionalUserId(authHeader?: string): Promise<string | null> {
    if (!authHeader || !authHeader.startsWith('Bearer ')) return null;
    const token = authHeader.slice(7).trim();
    const config = loadEnvConfig();
    try {
      const payload = await this.jwtService.verifyAsync<JwtAccessPayload>(token, {
        secret: config.jwtAccessSecret,
      });
      return payload.actorType === 'user' ? payload.sub : null;
    } catch {
      return null;
    }
  }

  async getLeaderboard(params: {
    boardKey: 'global' | 'tic-tac-toe';
    page?: number;
    limit?: number;
    currentUserId?: string | null;
  }): Promise<LeaderboardPageView> {
    const safePage = Math.max(1, params.page ?? 1);
    const safeLimit = Math.min(50, Math.max(1, params.limit ?? 20));
    const gameKey = 'tic-tac-toe';

    // Deterministic tie-breaking: rating DESC, wins DESC, gamesPlayed ASC, updatedAt ASC, userId ASC
    const allRows = await this.prisma.playerGameStats.findMany({
      where: {
        gameKey,
        gamesPlayed: { gte: 1 },
      },
      orderBy: [
        { rating: 'desc' },
        { wins: 'desc' },
        { gamesPlayed: 'asc' },
        { updatedAt: 'asc' },
        { userId: 'asc' },
      ],
      include: {
        user: true,
      },
    });

    const mapped: LeaderboardEntryView[] = allRows
      .filter((row) => Boolean(row.user))
      .map((row, index) => ({
        rank: index + 1,
        userId: row.userId,
        displayName: row.user.displayName,
        avatarKey: row.user.avatarKey,
        rating: row.rating,
        gamesPlayed: row.gamesPlayed,
        wins: row.wins,
        losses: row.losses,
        draws: row.draws,
        provisional: row.gamesPlayed < 5,
        isCurrentUser: Boolean(params.currentUserId && row.userId === params.currentUserId),
      }));

    const start = (safePage - 1) * safeLimit;
    const items = mapped.slice(start, start + safeLimit);
    const myEntry = params.currentUserId
      ? (mapped.find((entry) => entry.userId === params.currentUserId) ?? null)
      : null;

    const scopeNote =
      params.boardKey === 'global'
        ? 'Global ranking reflects overall platform rating across V1 supported ranked games (Tic Tac Toe).'
        : 'Tic Tac Toe ranked ladder (Elo starting at 1000, K=32, provisional under 5 matches).';

    return {
      boardKey: params.boardKey,
      scopeNote,
      items,
      myEntry,
      page: safePage,
      limit: safeLimit,
      total: mapped.length,
    };
  }
}
