import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  NotFoundException,
  Optional,
} from '@nestjs/common';
import type { MatchResult } from '@prisma/client';
import type { SessionActor } from '../../common/auth/auth.types';
import { AppLoggerService } from '../../common/logger/app-logger.service';
import { PrismaService } from '../../database/prisma.service';
import {
  TicTacToeEngine,
  type TicTacToePublicState,
  type TicTacToeState,
} from '../games/engine/tic-tac-toe.engine';
import {
  MATCH_COMPLETION_HANDLER,
  type MatchCompletionHandler,
} from './match-completion.interface';

export interface MatchPlayerPublic {
  seat: 'X' | 'O';
  actorId: string;
  actorType: 'user' | 'guest';
  displayName: string;
  avatarKey: string;
}

export interface MatchPublicView {
  matchId: string;
  roomId: string;
  gameKey: string;
  rulesVersion: number;
  isRanked: boolean;
  players: MatchPlayerPublic[];
  state: TicTacToePublicState;
  winner: MatchPlayerPublic | null;
  startedAt: string;
  completedAt: string | null;
}

export interface MoveSubmissionResult {
  accepted: boolean;
  idempotentReplay?: boolean;
  code?: string;
  message?: string;
  match: MatchPublicView;
}

export interface RematchResult {
  rematchStarted: boolean;
  requestedBy: MatchPlayerPublic;
  match?: MatchPublicView;
}

@Injectable()
export class MatchesService {
  private readonly engine = new TicTacToeEngine();
  private readonly rematchRequests = new Map<string, Set<string>>();

  constructor(
    private readonly prisma: PrismaService,
    private readonly logger: AppLoggerService,
    @Optional()
    @Inject(MATCH_COMPLETION_HANDLER)
    private readonly completionHandler?: MatchCompletionHandler,
  ) {}

  async getMatchForActor(actor: SessionActor, matchId: string): Promise<MatchPublicView> {
    const match = await this.prisma.match.findUnique({ where: { id: matchId } });
    if (!match) {
      throw new NotFoundException({ errorCode: 'MATCH_NOT_FOUND', message: 'Match not found.' });
    }
    if (!this.getActorSeat(actor, match)) {
      throw new ForbiddenException({
        errorCode: 'NOT_A_PARTICIPANT',
        message: 'You are not part of this match.',
      });
    }
    return this.toMatchPublicView(match);
  }

  async getLatestMatchForRoom(
    actor: SessionActor,
    roomId: string,
  ): Promise<MatchPublicView | null> {
    const room = await this.prisma.room.findUnique({ where: { id: roomId } });
    if (!room) {
      throw new NotFoundException({ errorCode: 'ROOM_NOT_FOUND', message: 'Room not found.' });
    }
    const isParticipant =
      actor.actorType === 'user'
        ? room.hostUserId === actor.id || room.guestUserId === actor.id
        : room.hostGuestId === actor.id || room.guestGuestId === actor.id;
    if (!isParticipant) {
      throw new ForbiddenException({
        errorCode: 'NOT_A_PARTICIPANT',
        message: 'You are not part of this room.',
      });
    }
    const matches = await this.prisma.match.findMany({
      where: { roomId },
      orderBy: { startedAt: 'desc' },
    });
    if (matches.length === 0) return null;
    return this.toMatchPublicView(matches[0]);
  }

  async submitMove(
    actor: SessionActor,
    params: {
      matchId: string;
      cellIndex: number;
      expectedMoveNumber: number;
      idempotencyKey: string;
    },
  ): Promise<MoveSubmissionResult> {
    const match = await this.prisma.match.findUnique({ where: { id: params.matchId } });
    if (!match) {
      throw new NotFoundException({ errorCode: 'MATCH_NOT_FOUND', message: 'Match not found.' });
    }

    const seat = this.getActorSeat(actor, match);
    if (!seat) {
      throw new ForbiddenException({
        errorCode: 'NOT_A_PARTICIPANT',
        message: 'You are not a player in this match.',
      });
    }

    const existingIdempotent = await this.prisma.move.findUnique({
      where: {
        matchId_idempotencyKey: {
          matchId: match.id,
          idempotencyKey: params.idempotencyKey,
        },
      },
    });
    if (existingIdempotent) {
      return {
        accepted: true,
        idempotentReplay: true,
        match: await this.toMatchPublicView(match),
      };
    }

    const currentState = this.toEngineState(match);
    const validation = this.engine.validateMove(currentState, seat, {
      cellIndex: params.cellIndex,
      expectedMoveNumber: params.expectedMoveNumber,
    });

    if (!validation.valid) {
      return {
        accepted: false,
        code: validation.code || 'INVALID_MOVE',
        message: validation.message || 'Move could not be applied.',
        match: await this.toMatchPublicView(match),
      };
    }

    const nextState = this.engine.applyMove(currentState, seat, {
      cellIndex: params.cellIndex,
      expectedMoveNumber: params.expectedMoveNumber,
    });

    const winnerUserId =
      nextState.outcome === 'X_WIN'
        ? match.playerXUserId
        : nextState.outcome === 'O_WIN'
          ? match.playerOUserId
          : null;

    const updatedMatch = await this.prisma.$transaction(async (tx) => {
      const guardUpdate = await tx.match.updateMany({
        where: {
          id: match.id,
          version: params.expectedMoveNumber,
          status: 'ACTIVE',
        },
        data: {
          boardState: nextState.board,
          nextTurn: nextState.nextTurn,
          version: nextState.version,
          status: nextState.status,
          result: nextState.outcome as MatchResult | null,
          winnerUserId,
          completedAt: nextState.status === 'COMPLETED' ? new Date() : null,
        },
      });

      if (guardUpdate.count !== 1) {
        throw new ConflictException({
          errorCode: 'STALE_MOVE',
          message: 'Board state changed. Syncing latest match state.',
        });
      }

      await tx.move.create({
        data: {
          matchId: match.id,
          playerActorId: actor.id,
          mark: seat,
          cellIndex: params.cellIndex,
          moveNumber: nextState.version,
          idempotencyKey: params.idempotencyKey,
        },
      });

      if (nextState.status === 'COMPLETED') {
        await tx.room.update({
          where: { id: match.roomId },
          data: { status: 'COMPLETED' },
        });

        if (this.completionHandler && nextState.outcome) {
          await this.completionHandler.onMatchCompleted(tx, {
            matchId: match.id,
            gameKey: match.gameKey,
            isRanked: match.isRanked,
            playerXUserId: match.playerXUserId,
            playerOUserId: match.playerOUserId,
            winnerUserId,
            result: nextState.outcome as MatchResult,
          });
        }
      }

      const fresh = await tx.match.findUnique({ where: { id: match.id } });
      if (!fresh) throw new Error('Match disappeared during transaction');
      return fresh;
    });

    if (nextState.status === 'COMPLETED') {
      this.logger.log(
        {
          event: 'match_completed',
          gameKey: match.gameKey,
          outcome: nextState.outcome,
          isRanked: match.isRanked,
        },
        'MatchesService',
      );
    }

    return {
      accepted: true,
      match: await this.toMatchPublicView(updatedMatch),
    };
  }

  async requestRematch(actor: SessionActor, matchId: string): Promise<RematchResult> {
    const match = await this.prisma.match.findUnique({ where: { id: matchId } });
    if (!match) {
      throw new NotFoundException({ errorCode: 'MATCH_NOT_FOUND', message: 'Match not found.' });
    }
    const seat = this.getActorSeat(actor, match);
    if (!seat) {
      throw new ForbiddenException({
        errorCode: 'NOT_A_PARTICIPANT',
        message: 'Only players in this match can request a rematch.',
      });
    }
    if (match.status !== 'COMPLETED') {
      throw new BadRequestException({
        errorCode: 'MATCH_STILL_ACTIVE',
        message: 'Wait until the current match ends before requesting a rematch.',
      });
    }

    const view = await this.toMatchPublicView(match);
    const requester = view.players.find((p) => p.seat === seat)!;

    let set = this.rematchRequests.get(matchId);
    if (!set) {
      set = new Set<string>();
      this.rematchRequests.set(matchId, set);
    }
    set.add(actor.id);

    if (set.size < 2) {
      return {
        rematchStarted: false,
        requestedBy: requester,
      };
    }

    this.rematchRequests.delete(matchId);

    const newMatch = await this.prisma.$transaction(async (tx) => {
      await tx.room.update({
        where: { id: match.roomId },
        data: { status: 'ACTIVE' },
      });

      // Alternate X and O seats on rematch for fairness
      return tx.match.create({
        data: {
          roomId: match.roomId,
          gameKey: match.gameKey,
          rulesVersion: match.rulesVersion,
          status: 'ACTIVE',
          playerXUserId: match.playerOUserId,
          playerXGuestId: match.playerOGuestId,
          playerOUserId: match.playerXUserId,
          playerOGuestId: match.playerXGuestId,
          boardState: '_________',
          nextTurn: 'X',
          version: 0,
          isRanked: match.isRanked,
        },
      });
    });

    this.logger.log({ event: 'match_rematch_started', gameKey: match.gameKey }, 'MatchesService');

    return {
      rematchStarted: true,
      requestedBy: requester,
      match: await this.toMatchPublicView(newMatch),
    };
  }

  async listMatchesForUser(
    actor: SessionActor,
    page = 1,
    limit = 20,
  ): Promise<{ items: MatchPublicView[]; page: number; limit: number; total: number }> {
    if (actor.actorType !== 'user') {
      return { items: [], page, limit, total: 0 };
    }

    const all = await this.prisma.match.findMany({
      where: {
        status: 'COMPLETED',
        OR: [{ playerXUserId: actor.id }, { playerOUserId: actor.id }],
      },
      orderBy: { completedAt: 'desc' },
    });

    const safePage = Math.max(1, page);
    const safeLimit = Math.min(50, Math.max(1, limit));
    const start = (safePage - 1) * safeLimit;
    const slice = all.slice(start, start + safeLimit);
    const items = await Promise.all(slice.map((m) => this.toMatchPublicView(m)));

    return {
      items,
      page: safePage,
      limit: safeLimit,
      total: all.length,
    };
  }

  private getActorSeat(
    actor: SessionActor,
    match: {
      playerXUserId: string | null;
      playerXGuestId: string | null;
      playerOUserId: string | null;
      playerOGuestId: string | null;
    },
  ): 'X' | 'O' | null {
    if (actor.actorType === 'user') {
      if (match.playerXUserId === actor.id) return 'X';
      if (match.playerOUserId === actor.id) return 'O';
      return null;
    }
    if (match.playerXGuestId === actor.id) return 'X';
    if (match.playerOGuestId === actor.id) return 'O';
    return null;
  }

  private toEngineState(match: {
    boardState: string;
    nextTurn: string;
    version: number;
    status: string;
    result: string | null;
  }): TicTacToeState {
    const evalRes = this.engine.evaluateBoard(match.boardState);
    return {
      board: match.boardState,
      nextTurn: match.nextTurn === 'O' ? 'O' : 'X',
      version: match.version,
      status: match.status === 'COMPLETED' ? 'COMPLETED' : 'ACTIVE',
      outcome: (match.result as TicTacToeState['outcome']) ?? evalRes.outcome,
      winningLine: evalRes.winningLine,
    };
  }

  private async toMatchPublicView(match: {
    id: string;
    roomId: string;
    gameKey: string;
    rulesVersion: number;
    isRanked: boolean;
    playerXUserId: string | null;
    playerXGuestId: string | null;
    playerOUserId: string | null;
    playerOGuestId: string | null;
    boardState: string;
    nextTurn: string;
    version: number;
    status: string;
    result: string | null;
    startedAt: Date;
    completedAt: Date | null;
  }): Promise<MatchPublicView> {
    const players: MatchPlayerPublic[] = [];

    const px = await this.resolvePlayer('X', match.playerXUserId, match.playerXGuestId);
    if (px) players.push(px);
    const po = await this.resolvePlayer('O', match.playerOUserId, match.playerOGuestId);
    if (po) players.push(po);

    const engineState = this.toEngineState(match);
    const publicState = this.engine.serializePublicState(engineState);

    let winner: MatchPlayerPublic | null = null;
    if (publicState.outcome === 'X_WIN') winner = px;
    if (publicState.outcome === 'O_WIN') winner = po;

    return {
      matchId: match.id,
      roomId: match.roomId,
      gameKey: match.gameKey,
      rulesVersion: match.rulesVersion,
      isRanked: match.isRanked,
      players,
      state: publicState,
      winner,
      startedAt: match.startedAt.toISOString(),
      completedAt: match.completedAt ? match.completedAt.toISOString() : null,
    };
  }

  private async resolvePlayer(
    seat: 'X' | 'O',
    userId: string | null,
    guestId: string | null,
  ): Promise<MatchPlayerPublic | null> {
    if (userId) {
      const user = await this.prisma.user.findUnique({ where: { id: userId } });
      if (!user) return null;
      return {
        seat,
        actorId: user.id,
        actorType: 'user',
        displayName: user.displayName,
        avatarKey: user.avatarKey,
      };
    }
    if (guestId) {
      const guest = await this.prisma.guestIdentity.findUnique({ where: { id: guestId } });
      if (!guest) return null;
      return {
        seat,
        actorId: guest.id,
        actorType: 'guest',
        displayName: guest.displayName,
        avatarKey: guest.avatarKey,
      };
    }
    return null;
  }
}
