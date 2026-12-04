import {
  ConflictException,
  ForbiddenException,
  GoneException,
  NotFoundException,
} from '@nestjs/common';
import { InMemoryPrismaService } from '../../../test/in-memory-prisma';
import type { SessionActor } from '../../common/auth/auth.types';
import { AppLoggerService } from '../../common/logger/app-logger.service';
import type { PrismaService } from '../../database/prisma.service';
import { normalizeRoomCode } from './room-code.util';
import { RoomsService } from './rooms.service';

describe('RoomsService', () => {
  let prisma: InMemoryPrismaService;
  let service: RoomsService;
  let host: SessionActor;
  let joinerA: SessionActor;
  let joinerB: SessionActor;

  beforeEach(async () => {
    prisma = new InMemoryPrismaService();
    service = new RoomsService(prisma as unknown as PrismaService, new AppLoggerService());

    const g1 = await prisma.guestIdentity.create({
      data: {
        guestTokenHash: 'h1',
        displayName: 'HostGuest',
        avatarKey: 'guest',
        expiresAt: new Date(Date.now() + 86400_000),
      },
    });
    const g2 = await prisma.guestIdentity.create({
      data: {
        guestTokenHash: 'h2',
        displayName: 'JoinerA',
        avatarKey: 'guest',
        expiresAt: new Date(Date.now() + 86400_000),
      },
    });
    const g3 = await prisma.guestIdentity.create({
      data: {
        guestTokenHash: 'h3',
        displayName: 'JoinerB',
        avatarKey: 'guest',
        expiresAt: new Date(Date.now() + 86400_000),
      },
    });

    host = { actorType: 'guest', id: String(g1.id), displayName: 'HostGuest', avatarKey: 'guest' };
    joinerA = { actorType: 'guest', id: String(g2.id), displayName: 'JoinerA', avatarKey: 'guest' };
    joinerB = { actorType: 'guest', id: String(g3.id), displayName: 'JoinerB', avatarKey: 'guest' };
  });

  it('generates unambiguous 6-char room codes and normalizes deep links', async () => {
    const room = await service.createRoom(host, {});
    expect(room.code).toMatch(/^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}$/);
    expect(room.code).not.toMatch(/[0O1I]/);
    expect(normalizeRoomCode(`https://playroom.example.com/join/${room.code.toLowerCase()}`)).toBe(
      room.code,
    );
    expect(normalizeRoomCode(`playroom://join/${room.code}`)).toBe(room.code);
  });

  it('prevents host self-join, handles idempotent join, and rejects second joiner race', async () => {
    const created = await service.createRoom(host, {});

    await expect(service.joinRoom(host, { code: created.code })).rejects.toThrow(ConflictException);

    const [resA, resB] = await Promise.allSettled([
      service.joinRoom(joinerA, { code: created.code.toLowerCase() }),
      service.joinRoom(joinerB, { code: created.code }),
    ]);

    const fulfilled = [resA, resB].filter((r) => r.status === 'fulfilled');
    const rejected = [resA, resB].filter((r) => r.status === 'rejected');
    expect(fulfilled).toHaveLength(1);
    expect(rejected).toHaveLength(1);

    // Winner can idempotently call join again
    const winner = fulfilled[0].status === 'fulfilled' ? fulfilled[0].value : null;
    expect(winner?.status).toBe('ACTIVE');
    expect(winner?.activeMatchId).toBeTruthy();

    const replay = await service.joinRoom(joinerA, { code: created.code });
    expect(replay.roomId).toBe(created.roomId);
  });

  it('rejects expired, invalid, and cancelled rooms cleanly', async () => {
    await expect(service.joinRoom(joinerA, { code: 'ZZZZZZ' })).rejects.toThrow(NotFoundException);

    const room = await service.createRoom(host, {});
    await expect(service.cancelRoom(joinerA, room.roomId)).rejects.toThrow(ForbiddenException);

    const cancelled = await service.cancelRoom(host, room.roomId);
    expect(cancelled.status).toBe('CANCELLED');
    await expect(service.joinRoom(joinerA, { code: room.code })).rejects.toThrow(GoneException);

    const room2 = await service.createRoom(host, {});
    prisma.rooms[room2.roomId].expiresAt = new Date(Date.now() - 1000);
    await expect(service.joinRoom(joinerA, { code: room2.code })).rejects.toThrow(GoneException);
  });
});
