import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  GoneException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import type { SessionActor } from '../../common/auth/auth.types';
import { hashRoomCode } from '../../common/auth/crypto.util';
import { AppLoggerService } from '../../common/logger/app-logger.service';
import { loadEnvConfig } from '../../config/env.config';
import { PrismaService } from '../../database/prisma.service';
import type { CreateRoomDto, JoinRoomDto } from './dto/rooms.dto';
import { generateReadableRoomCode, normalizeRoomCode } from './room-code.util';

export interface PublicRoomPlayer {
  seat: 'X' | 'O';
  actorId: string;
  actorType: 'user' | 'guest';
  displayName: string;
  avatarKey: string;
}

export interface PublicRoomView {
  roomId: string;
  code: string;
  gameKey: string;
  status: string;
  inviteUri: string;
  customSchemeUri: string;
  expiresAt: string;
  players: PublicRoomPlayer[];
  activeMatchId: string | null;
}

@Injectable()
export class RoomsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly logger: AppLoggerService,
  ) {}

  async createRoom(actor: SessionActor, dto: CreateRoomDto): Promise<PublicRoomView> {
    const config = loadEnvConfig();
    const gameKey = dto.gameKey || 'tic-tac-toe';

    await this.prisma.gameDefinition.upsert({
      where: { key: 'tic-tac-toe' },
      update: {},
      create: {
        key: 'tic-tac-toe',
        displayName: 'Tic Tac Toe',
        enabled: true,
        rankingEnabled: true,
        rulesVersion: 1,
      },
    });

    const game = await this.prisma.gameDefinition.findUnique({ where: { key: gameKey } });
    if (!game || !game.enabled) {
      throw new BadRequestException({
        errorCode: 'GAME_UNAVAILABLE',
        message: 'That game is not available right now.',
      });
    }

    let code = '';
    let codeHash = '';
    for (let attempt = 0; attempt < 8; attempt++) {
      const candidate = generateReadableRoomCode(6);
      const candidateHash = hashRoomCode(candidate, config.jwtAccessSecret);
      const existing = await this.prisma.room.findUnique({ where: { codeHash: candidateHash } });
      if (!existing) {
        code = candidate;
        codeHash = candidateHash;
        break;
      }
    }

    if (!code) {
      throw new ConflictException({
        errorCode: 'ROOM_CODE_GENERATION_FAILED',
        message: 'Could not allocate a room code. Please try again.',
      });
    }

    const expiresAt = new Date(Date.now() + config.roomTtlSeconds * 1000);
    const room = await this.prisma.room.create({
      data: {
        code,
        codeHash,
        gameKey,
        status: 'WAITING',
        hostUserId: actor.actorType === 'user' ? actor.id : null,
        hostGuestId: actor.actorType === 'guest' ? actor.id : null,
        expiresAt,
      },
      include: {
        hostUser: true,
        hostGuest: true,
        matches: {
          orderBy: { startedAt: 'desc' },
          take: 1,
        },
      },
    });

    this.logger.log({ event: 'room_created', gameKey }, 'RoomsService');
    return this.toPublicRoomView(room);
  }

  async joinRoom(actor: SessionActor, dto: JoinRoomDto): Promise<PublicRoomView> {
    const config = loadEnvConfig();
    const normalized = normalizeRoomCode(dto.code);
    if (normalized.length !== 6) {
      throw new BadRequestException({
        errorCode: 'INVALID_ROOM_CODE',
        message: "That room code doesn't look right. Check it and try again.",
      });
    }

    const codeHash = hashRoomCode(normalized, config.jwtAccessSecret);
    const room = await this.prisma.room.findUnique({
      where: { codeHash },
      include: {
        hostUser: true,
        hostGuest: true,
        matches: {
          orderBy: { startedAt: 'desc' },
          take: 1,
        },
      },
    });

    if (!room) {
      throw new NotFoundException({
        errorCode: 'ROOM_NOT_FOUND',
        message: "That room code doesn't look right. Check it and try again.",
      });
    }

    const now = new Date();
    if (room.status === 'EXPIRED' || (room.status === 'WAITING' && room.expiresAt <= now)) {
      if (room.status === 'WAITING') {
        await this.prisma.room.update({
          where: { id: room.id },
          data: { status: 'EXPIRED' },
        });
      }
      throw new GoneException({
        errorCode: 'ROOM_EXPIRED',
        message: 'This room has expired. Create a new room to play.',
      });
    }

    if (room.status === 'CANCELLED') {
      throw new GoneException({
        errorCode: 'ROOM_CANCELLED',
        message: 'This room was cancelled by the host.',
      });
    }

    if (room.status === 'COMPLETED') {
      throw new GoneException({
        errorCode: 'ROOM_COMPLETED',
        message: 'This match has already ended.',
      });
    }

    const isHost =
      (actor.actorType === 'user' && room.hostUserId === actor.id) ||
      (actor.actorType === 'guest' && room.hostGuestId === actor.id);

    if (isHost) {
      throw new ConflictException({
        errorCode: 'SELF_JOIN_NOT_ALLOWED',
        message: 'You are already hosting this room. Share the code with a friend to play.',
      });
    }

    const isAlreadySecondPlayer =
      (actor.actorType === 'user' && room.guestUserId === actor.id) ||
      (actor.actorType === 'guest' && room.guestGuestId === actor.id);

    if (isAlreadySecondPlayer) {
      return this.toPublicRoomView(room);
    }

    if (room.status !== 'WAITING' || room.guestUserId || room.guestGuestId) {
      throw new ConflictException({
        errorCode: 'ROOM_FULL',
        message: 'This room already has two players.',
      });
    }

    const updatedRoom = await this.prisma.$transaction(async (tx) => {
      const claim = await tx.room.updateMany({
        where: {
          id: room.id,
          status: 'WAITING',
          guestUserId: null,
          guestGuestId: null,
        },
        data: {
          status: 'ACTIVE',
          guestUserId: actor.actorType === 'user' ? actor.id : null,
          guestGuestId: actor.actorType === 'guest' ? actor.id : null,
        },
      });

      if (claim.count !== 1) {
        throw new ConflictException({
          errorCode: 'ROOM_FULL',
          message: 'This room already has two players.',
        });
      }

      const isRanked = Boolean(room.hostUserId && actor.actorType === 'user');
      await tx.match.create({
        data: {
          roomId: room.id,
          gameKey: room.gameKey,
          rulesVersion: 1,
          status: 'ACTIVE',
          playerXUserId: room.hostUserId,
          playerXGuestId: room.hostGuestId,
          playerOUserId: actor.actorType === 'user' ? actor.id : null,
          playerOGuestId: actor.actorType === 'guest' ? actor.id : null,
          boardState: '_________',
          nextTurn: 'X',
          version: 0,
          isRanked,
        },
      });

      return tx.room.findUnique({
        where: { id: room.id },
        include: {
          hostUser: true,
          hostGuest: true,
          matches: {
            orderBy: { startedAt: 'desc' },
            take: 1,
          },
        },
      });
    });

    if (!updatedRoom) {
      throw new NotFoundException({ errorCode: 'ROOM_NOT_FOUND', message: 'Room not found.' });
    }

    this.logger.log({ event: 'room_joined', gameKey: room.gameKey }, 'RoomsService');
    return this.toPublicRoomView(updatedRoom);
  }

  async getRoomByCode(actor: SessionActor, rawCode: string): Promise<PublicRoomView> {
    const config = loadEnvConfig();
    const normalized = normalizeRoomCode(rawCode);
    const codeHash = hashRoomCode(normalized, config.jwtAccessSecret);

    const room = await this.prisma.room.findUnique({
      where: { codeHash },
      include: {
        hostUser: true,
        hostGuest: true,
        matches: {
          orderBy: { startedAt: 'desc' },
          take: 1,
        },
      },
    });

    if (!room) {
      throw new NotFoundException({
        errorCode: 'ROOM_NOT_FOUND',
        message: "That room code doesn't look right. Check it and try again.",
      });
    }

    if (room.status === 'WAITING' && room.expiresAt <= new Date()) {
      const expired = await this.prisma.room.update({
        where: { id: room.id },
        data: { status: 'EXPIRED' },
        include: {
          hostUser: true,
          hostGuest: true,
          matches: { orderBy: { startedAt: 'desc' }, take: 1 },
        },
      });
      return this.toPublicRoomView(expired);
    }

    const isParticipant = this.isActorParticipant(actor, room);
    const view = await this.toPublicRoomView(room);
    if (!isParticipant) {
      return {
        ...view,
        activeMatchId: null,
      };
    }
    return view;
  }

  async cancelRoom(actor: SessionActor, roomId: string): Promise<PublicRoomView> {
    const room = await this.prisma.room.findUnique({
      where: { id: roomId },
      include: {
        hostUser: true,
        hostGuest: true,
        matches: { orderBy: { startedAt: 'desc' }, take: 1 },
      },
    });

    if (!room) {
      throw new NotFoundException({ errorCode: 'ROOM_NOT_FOUND', message: 'Room not found.' });
    }

    const isHost =
      (actor.actorType === 'user' && room.hostUserId === actor.id) ||
      (actor.actorType === 'guest' && room.hostGuestId === actor.id);

    if (!isHost) {
      throw new ForbiddenException({
        errorCode: 'FORBIDDEN',
        message: 'Only the room host can cancel this room.',
      });
    }

    if (room.status !== 'WAITING') {
      throw new ConflictException({
        errorCode: 'ROOM_CANNOT_CANCEL',
        message: 'Only waiting rooms can be cancelled.',
      });
    }

    const cancelled = await this.prisma.room.update({
      where: { id: room.id },
      data: { status: 'CANCELLED' },
      include: {
        hostUser: true,
        hostGuest: true,
        matches: { orderBy: { startedAt: 'desc' }, take: 1 },
      },
    });

    return this.toPublicRoomView(cancelled);
  }

  renderJoinFallbackHtml(rawCode: string): string {
    const config = loadEnvConfig();
    const code = normalizeRoomCode(rawCode);
    const customSchemeUrl = `${config.appCustomScheme.replace(/\/$/, '')}/${code}`;
    return `<!doctype html>
<html>
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width,initial-scale=1" />
    <title>Join ${config.appName} Room ${code}</title>
  </head>
  <body style="font-family:system-ui,sans-serif;padding:32px;max-width:440px;margin:0 auto;background:#f6f6f4;color:#141619;">
    <h1>${config.appName}</h1>
    <p>Join Tic Tac Toe room <strong>${code}</strong>:</p>
    <p><a href="${customSchemeUrl}" style="display:inline-block;padding:12px 20px;background:#2152d4;color:#fff;text-decoration:none;border-radius:10px;font-weight:600;">Open in ${config.appName}</a></p>
    <p style="color:#5a606d;font-size:14px;">If the app does not open automatically, enter code <strong>${code}</strong> inside the app.</p>
  </body>
</html>`;
  }

  private isActorParticipant(
    actor: SessionActor,
    room: {
      hostUserId: string | null;
      hostGuestId: string | null;
      guestUserId: string | null;
      guestGuestId: string | null;
    },
  ): boolean {
    if (actor.actorType === 'user') {
      return room.hostUserId === actor.id || room.guestUserId === actor.id;
    }
    return room.hostGuestId === actor.id || room.guestGuestId === actor.id;
  }

  private async toPublicRoomView(room: {
    id: string;
    code: string;
    gameKey: string;
    status: string;
    expiresAt: Date;
    hostUserId: string | null;
    hostGuestId: string | null;
    guestUserId: string | null;
    guestGuestId: string | null;
    hostUser?: { id: string; displayName: string; avatarKey: string } | null;
    hostGuest?: { id: string; displayName: string; avatarKey: string } | null;
    matches?: { id: string }[];
  }): Promise<PublicRoomView> {
    const config = loadEnvConfig();
    const players: PublicRoomPlayer[] = [];

    if (room.hostUser) {
      players.push({
        seat: 'X',
        actorId: room.hostUser.id,
        actorType: 'user',
        displayName: room.hostUser.displayName,
        avatarKey: room.hostUser.avatarKey,
      });
    } else if (room.hostGuest) {
      players.push({
        seat: 'X',
        actorId: room.hostGuest.id,
        actorType: 'guest',
        displayName: room.hostGuest.displayName,
        avatarKey: room.hostGuest.avatarKey,
      });
    }

    if (room.guestUserId) {
      const guestUser = await this.prisma.user.findUnique({ where: { id: room.guestUserId } });
      if (guestUser) {
        players.push({
          seat: 'O',
          actorId: guestUser.id,
          actorType: 'user',
          displayName: guestUser.displayName,
          avatarKey: guestUser.avatarKey,
        });
      }
    } else if (room.guestGuestId) {
      const guestPlayer = await this.prisma.guestIdentity.findUnique({
        where: { id: room.guestGuestId },
      });
      if (guestPlayer) {
        players.push({
          seat: 'O',
          actorId: guestPlayer.id,
          actorType: 'guest',
          displayName: guestPlayer.displayName,
          avatarKey: guestPlayer.avatarKey,
        });
      }
    }

    const base = config.appDeepLinkBase.replace(/\/$/, '');
    const scheme = config.appCustomScheme.replace(/\/$/, '');

    return {
      roomId: room.id,
      code: room.code,
      gameKey: room.gameKey,
      status: room.status,
      inviteUri: `${base}/${room.code}`,
      customSchemeUri: `${scheme}/${room.code}`,
      expiresAt: room.expiresAt.toISOString(),
      players,
      activeMatchId: room.matches?.[0]?.id ?? null,
    };
  }
}
