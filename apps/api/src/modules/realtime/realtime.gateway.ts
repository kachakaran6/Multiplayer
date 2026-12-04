import {
  ConnectedSocket,
  MessageBody,
  OnGatewayConnection,
  OnGatewayDisconnect,
  SubscribeMessage,
  WebSocketGateway,
  WebSocketServer,
} from '@nestjs/websockets';
import { JwtService } from '@nestjs/jwt';
import { plainToInstance } from 'class-transformer';
import { validateSync } from 'class-validator';
import type { Server, Socket } from 'socket.io';
import type { JwtAccessPayload, SessionActor } from '../../common/auth/auth.types';
import { hashSecretToken } from '../../common/auth/crypto.util';
import { AppLoggerService } from '../../common/logger/app-logger.service';
import { loadEnvConfig } from '../../config/env.config';
import { PrismaService } from '../../database/prisma.service';
import { MatchesService } from '../matches/matches.service';
import { RoomsService } from '../rooms/rooms.service';
import {
  GameLeaveSocketDto,
  GameMoveSocketDto,
  RematchRequestSocketDto,
  RoomJoinSocketDto,
} from './realtime.dto';

interface AuthenticatedSocket extends Socket {
  data: {
    actor?: SessionActor;
    joinedRoomIds?: Set<string>;
  };
}

@WebSocketGateway({
  cors: {
    origin: true,
    credentials: true,
  },
  pingInterval: 20000,
  pingTimeout: 10000,
})
export class RealtimeGateway implements OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer()
  server!: Server;

  constructor(
    private readonly jwtService: JwtService,
    private readonly prisma: PrismaService,
    private readonly roomsService: RoomsService,
    private readonly matchesService: MatchesService,
    private readonly logger: AppLoggerService,
  ) {}

  async handleConnection(client: AuthenticatedSocket): Promise<void> {
    const token = this.extractToken(client);
    if (!token) {
      client.disconnect(true);
      return;
    }

    const actor = await this.authenticateToken(token);
    if (!actor) {
      client.disconnect(true);
      return;
    }

    client.data.actor = actor;
    client.data.joinedRoomIds = new Set<string>();
    client.emit('connection:status', {
      playerId: actor.id,
      status: 'connected',
    });
  }

  handleDisconnect(client: AuthenticatedSocket): void {
    const actor = client.data.actor;
    const rooms = client.data.joinedRoomIds;
    if (!actor || !rooms || rooms.size === 0) return;

    for (const roomId of rooms) {
      this.server.to(this.roomChannel(roomId)).emit('connection:status', {
        playerId: actor.id,
        status: 'reconnecting',
      });
      this.server.to(this.roomChannel(roomId)).emit('room:player_left', {
        roomId,
        playerId: actor.id,
        reconnectDeadlineSeconds: 60,
      });
    }
  }

  @SubscribeMessage('room:join')
  async handleRoomJoin(
    @ConnectedSocket() client: AuthenticatedSocket,
    @MessageBody() rawPayload: unknown,
  ) {
    const actor = await this.ensureAuthenticated(client);
    if (!actor) return { ok: false, code: 'UNAUTHORIZED', message: 'Authentication required.' };

    const dto = this.validateDto(RoomJoinSocketDto, rawPayload);
    if (!dto.ok) return dto;

    try {
      const room = await this.roomsService.getRoomByCode(actor, dto.value.roomCode);
      const isParticipant = room.players.some((p) => p.actorId === actor.id);
      if (!isParticipant) {
        return {
          ok: false,
          code: 'NOT_A_PARTICIPANT',
          message: 'Join the room before connecting to realtime updates.',
        };
      }

      const channel = this.roomChannel(room.roomId);
      await client.join(channel);
      client.data.joinedRoomIds?.add(room.roomId);

      client.emit('room:state', room);
      client.to(channel).emit('room:player_joined', {
        roomId: room.roomId,
        player: room.players.find((p) => p.actorId === actor.id),
      });
      this.server.to(channel).emit('connection:status', {
        playerId: actor.id,
        status: 'connected',
      });

      const match = await this.matchesService.getLatestMatchForRoom(actor, room.roomId);
      if (match) {
        client.emit('game:started', match);
        client.emit('game:state', match);
      }

      return { ok: true, room, match };
    } catch (error) {
      return this.toAckError(error);
    }
  }

  @SubscribeMessage('game:move')
  async handleGameMove(
    @ConnectedSocket() client: AuthenticatedSocket,
    @MessageBody() rawPayload: unknown,
  ) {
    const actor = await this.ensureAuthenticated(client);
    if (!actor) return { ok: false, code: 'UNAUTHORIZED', message: 'Authentication required.' };

    const dto = this.validateDto(GameMoveSocketDto, rawPayload);
    if (!dto.ok) return dto;

    try {
      const result = await this.matchesService.submitMove(actor, dto.value);
      if (!result.accepted) {
        const rejection = {
          code: result.code || 'INVALID_MOVE',
          message: result.message || 'Move was rejected.',
          currentVersion: result.match.state.version,
          match: result.match,
        };
        client.emit('game:move_rejected', rejection);
        return { ok: false, ...rejection };
      }

      const channel = this.roomChannel(result.match.roomId);
      if (!result.idempotentReplay) {
        this.server.to(channel).emit('game:state', result.match);
        if (result.match.state.status === 'COMPLETED') {
          this.server.to(channel).emit('game:completed', {
            matchId: result.match.matchId,
            outcome: result.match.state.outcome,
            winner: result.match.winner,
            finalState: result.match,
          });
        }
      }

      return {
        ok: true,
        idempotentReplay: Boolean(result.idempotentReplay),
        match: result.match,
      };
    } catch (error) {
      const ackErr = this.toAckError(error);
      client.emit('game:move_rejected', ackErr);
      return ackErr;
    }
  }

  @SubscribeMessage('game:rematch:request')
  async handleRematchRequest(
    @ConnectedSocket() client: AuthenticatedSocket,
    @MessageBody() rawPayload: unknown,
  ) {
    const actor = client.data.actor;
    if (!actor) return { ok: false, code: 'UNAUTHORIZED', message: 'Authentication required.' };

    const dto = this.validateDto(RematchRequestSocketDto, rawPayload);
    if (!dto.ok) return dto;

    try {
      const existingMatch = await this.matchesService.getMatchForActor(actor, dto.value.matchId);
      const res = await this.matchesService.requestRematch(actor, dto.value.matchId);
      const channel = this.roomChannel(existingMatch.roomId);

      if (!res.rematchStarted) {
        this.server.to(channel).emit('game:rematch_requested', {
          matchId: dto.value.matchId,
          requestedBy: res.requestedBy,
        });
        return { ok: true, rematchStarted: false };
      }

      this.server.to(channel).emit('game:rematch_started', res.match);
      this.server.to(channel).emit('game:state', res.match);
      return { ok: true, rematchStarted: true, match: res.match };
    } catch (error) {
      return this.toAckError(error);
    }
  }

  @SubscribeMessage('game:leave')
  async handleGameLeave(
    @ConnectedSocket() client: AuthenticatedSocket,
    @MessageBody() rawPayload: unknown,
  ) {
    const actor = client.data.actor;
    if (!actor) return { ok: false, code: 'UNAUTHORIZED', message: 'Authentication required.' };

    const dto = this.validateDto(GameLeaveSocketDto, rawPayload);
    if (!dto.ok) return dto;

    const channel = this.roomChannel(dto.value.roomId);
    await client.leave(channel);
    client.data.joinedRoomIds?.delete(dto.value.roomId);
    client.to(channel).emit('room:player_left', {
      roomId: dto.value.roomId,
      playerId: actor.id,
      reconnectDeadlineSeconds: 0,
    });

    this.logger.log({ event: 'room_left', roomId: dto.value.roomId }, 'RealtimeGateway');
    return { ok: true };
  }

  private async ensureAuthenticated(client: AuthenticatedSocket): Promise<SessionActor | null> {
    if (client.data.actor) return client.data.actor;
    const token = this.extractToken(client);
    if (!token) return null;
    const actor = await this.authenticateToken(token);
    if (!actor) return null;
    client.data.actor = actor;
    client.data.joinedRoomIds = client.data.joinedRoomIds ?? new Set<string>();
    return actor;
  }

  private roomChannel(roomId: string): string {
    return `room:${roomId}`;
  }

  private extractToken(client: Socket): string | null {
    const authToken = client.handshake.auth?.token;
    if (typeof authToken === 'string' && authToken.trim()) {
      return authToken.trim();
    }
    const header = client.handshake.headers?.authorization;
    if (typeof header === 'string' && header.startsWith('Bearer ')) {
      return header.slice(7).trim();
    }
    return null;
  }

  private async authenticateToken(token: string): Promise<SessionActor | null> {
    const config = loadEnvConfig();
    try {
      const payload = await this.jwtService.verifyAsync<JwtAccessPayload>(token, {
        secret: config.jwtAccessSecret,
      });
      if (payload.actorType === 'user') {
        const user = await this.prisma.user.findUnique({ where: { id: payload.sub } });
        if (!user) return null;
        return {
          actorType: 'user',
          id: user.id,
          displayName: user.displayName,
          avatarKey: user.avatarKey,
        };
      }
      if (payload.actorType === 'guest' && payload.jti) {
        const hash = hashSecretToken(payload.jti, config.guestTokenSecret);
        const guest = await this.prisma.guestIdentity.findFirst({
          where: {
            id: payload.sub,
            guestTokenHash: hash,
            expiresAt: { gt: new Date() },
          },
        });
        if (!guest) return null;
        return {
          actorType: 'guest',
          id: guest.id,
          displayName: guest.displayName,
          avatarKey: guest.avatarKey,
        };
      }
      return null;
    } catch {
      return null;
    }
  }

  private validateDto<T extends object>(
    cls: new () => T,
    raw: unknown,
  ): { ok: true; value: T } | { ok: false; code: string; message: string } {
    const instance = plainToInstance(cls, raw ?? {});
    const errors = validateSync(instance, { whitelist: true, forbidNonWhitelisted: true });
    if (errors.length > 0) {
      return {
        ok: false,
        code: 'INVALID_PAYLOAD',
        message: 'Invalid event payload.',
      };
    }
    return { ok: true, value: instance };
  }

  private toAckError(error: unknown): { ok: false; code: string; message: string } {
    if (error && typeof error === 'object' && 'getResponse' in error) {
      const resp = (error as { getResponse: () => unknown }).getResponse();
      if (resp && typeof resp === 'object') {
        const record = resp as Record<string, unknown>;
        return {
          ok: false,
          code: typeof record.errorCode === 'string' ? record.errorCode : 'REQUEST_ERROR',
          message: typeof record.message === 'string' ? record.message : 'Request failed.',
        };
      }
    }
    return {
      ok: false,
      code: 'INTERNAL_ERROR',
      message: 'Something went wrong. Please try again.',
    };
  }
}
