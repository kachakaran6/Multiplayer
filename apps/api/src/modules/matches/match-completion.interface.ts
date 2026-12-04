import type { MatchResult } from '@prisma/client';

export const MATCH_COMPLETION_HANDLER = 'MATCH_COMPLETION_HANDLER';

export interface CompletedMatchContext {
  matchId: string;
  gameKey: string;
  isRanked: boolean;
  playerXUserId: string | null;
  playerOUserId: string | null;
  winnerUserId: string | null;
  result: MatchResult;
}

export interface MatchCompletionHandler {
  onMatchCompleted(tx: unknown, context: CompletedMatchContext): Promise<void>;
}
