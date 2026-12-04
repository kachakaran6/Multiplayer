import { Injectable } from '@nestjs/common';
import type { Prisma } from '@prisma/client';
import { PrismaService } from '../../database/prisma.service';
import type {
  CompletedMatchContext,
  MatchCompletionHandler,
} from '../matches/match-completion.interface';

export interface PlayerStatsView {
  gameKey: string;
  gamesPlayed: number;
  wins: number;
  losses: number;
  draws: number;
  winRate: number;
  rating: number;
  currentStreak: number;
  bestStreak: number;
  provisional: boolean;
}

@Injectable()
export class StatisticsService implements MatchCompletionHandler {
  constructor(private readonly prisma: PrismaService) {}

  async getTicTacToeStats(userId: string): Promise<PlayerStatsView> {
    const row = await this.prisma.playerGameStats.findUnique({
      where: {
        userId_gameKey: {
          userId,
          gameKey: 'tic-tac-toe',
        },
      },
    });

    if (!row) {
      return {
        gameKey: 'tic-tac-toe',
        gamesPlayed: 0,
        wins: 0,
        losses: 0,
        draws: 0,
        winRate: 0,
        rating: 1000,
        currentStreak: 0,
        bestStreak: 0,
        provisional: true,
      };
    }

    const winRate = row.gamesPlayed > 0 ? Math.round((row.wins / row.gamesPlayed) * 100) : 0;

    return {
      gameKey: row.gameKey,
      gamesPlayed: row.gamesPlayed,
      wins: row.wins,
      losses: row.losses,
      draws: row.draws,
      winRate,
      rating: row.rating,
      currentStreak: row.currentStreak,
      bestStreak: row.bestStreak,
      provisional: row.gamesPlayed < 5,
    };
  }

  async onMatchCompleted(txUnknown: unknown, context: CompletedMatchContext): Promise<void> {
    // Only server-verified matches between two registered players update permanent ranked stats.
    if (!context.isRanked || !context.playerXUserId || !context.playerOUserId) {
      return;
    }

    const tx = txUnknown as Prisma.TransactionClient;

    // Idempotency guard via ratingEvents check if already processed
    const existingEvents = await tx.ratingEvent.findMany({
      where: { matchId: context.matchId },
    });
    if (existingEvents.length > 0) {
      return;
    }

    const xStats = await this.getOrCreateStats(tx, context.playerXUserId, context.gameKey);
    const oStats = await this.getOrCreateStats(tx, context.playerOUserId, context.gameKey);

    const xScore = context.result === 'X_WIN' ? 1 : context.result === 'DRAW' ? 0.5 : 0;
    const oScore = 1 - xScore;

    const { newRatingA: nextXRating, newRatingB: nextORating } = this.calculateElo(
      xStats.rating,
      oStats.rating,
      xScore,
    );

    await this.applyStatsUpdate(tx, xStats, xScore, nextXRating);
    await this.applyStatsUpdate(tx, oStats, oScore, nextORating);

    await tx.ratingEvent.create({
      data: {
        matchId: context.matchId,
        userId: context.playerXUserId,
        beforeRating: xStats.rating,
        afterRating: nextXRating,
        delta: nextXRating - xStats.rating,
      },
    });
    await tx.ratingEvent.create({
      data: {
        matchId: context.matchId,
        userId: context.playerOUserId,
        beforeRating: oStats.rating,
        afterRating: nextORating,
        delta: nextORating - oStats.rating,
      },
    });
  }

  calculateElo(
    ratingA: number,
    ratingB: number,
    scoreA: number,
    kFactor = 32,
    floor = 100,
  ): { newRatingA: number; newRatingB: number } {
    const expectedA = 1 / (1 + Math.pow(10, (ratingB - ratingA) / 400));
    const expectedB = 1 - expectedA;
    const newRatingA = Math.max(floor, Math.round(ratingA + kFactor * (scoreA - expectedA)));
    const newRatingB = Math.max(floor, Math.round(ratingB + kFactor * (1 - scoreA - expectedB)));
    return { newRatingA, newRatingB };
  }

  private async getOrCreateStats(tx: Prisma.TransactionClient, userId: string, gameKey: string) {
    const existing = await tx.playerGameStats.findUnique({
      where: { userId_gameKey: { userId, gameKey } },
    });
    if (existing) return existing;
    return tx.playerGameStats.create({
      data: {
        userId,
        gameKey,
        gamesPlayed: 0,
        wins: 0,
        losses: 0,
        draws: 0,
        rating: 1000,
        currentStreak: 0,
        bestStreak: 0,
      },
    });
  }

  private async applyStatsUpdate(
    tx: Prisma.TransactionClient,
    current: {
      id: string;
      gamesPlayed: number;
      wins: number;
      losses: number;
      draws: number;
      currentStreak: number;
      bestStreak: number;
    },
    score: number,
    nextRating: number,
  ) {
    const isWin = score === 1;
    const isLoss = score === 0;
    const isDraw = score === 0.5;
    const nextStreak = isWin ? current.currentStreak + 1 : 0;
    const nextBest = Math.max(current.bestStreak, nextStreak);

    await tx.playerGameStats.update({
      where: { id: current.id },
      data: {
        gamesPlayed: current.gamesPlayed + 1,
        wins: current.wins + (isWin ? 1 : 0),
        losses: current.losses + (isLoss ? 1 : 0),
        draws: current.draws + (isDraw ? 1 : 0),
        rating: nextRating,
        currentStreak: nextStreak,
        bestStreak: nextBest,
      },
    });
  }
}
