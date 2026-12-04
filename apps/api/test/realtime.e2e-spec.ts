import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { io, type Socket } from 'socket.io-client';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/database/prisma.service';
import { InMemoryPrismaService } from './in-memory-prisma';

describe('Realtime Tic Tac Toe (Socket.IO e2e)', () => {
  let app: INestApplication;
  let baseUrl: string;
  let prisma: InMemoryPrismaService;

  beforeAll(async () => {
    process.env.SKIP_DB_CONNECT = 'true';
    prisma = new InMemoryPrismaService();
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(PrismaService)
      .useValue(prisma)
      .compile();

    app = moduleRef.createNestApplication();
    app.useGlobalPipes(
      new ValidationPipe({
        whitelist: true,
        forbidNonWhitelisted: true,
        transform: true,
      }),
    );
    await app.listen(0);
    const addr = app.getHttpServer().address();
    const port = typeof addr === 'object' && addr ? addr.port : 3000;
    baseUrl = `http://127.0.0.1:${port}`;
  });

  afterAll(async () => {
    await app.close();
  });

  function connectSocket(token: string): Promise<Socket> {
    return new Promise((resolve, reject) => {
      const socket = io(baseUrl, {
        transports: ['websocket'],
        auth: { token },
        reconnection: false,
      });
      socket.on('connect', () => resolve(socket));
      socket.on('connect_error', reject);
    });
  }

  function emitAck<T>(socket: Socket, event: string, payload: unknown): Promise<T> {
    return new Promise((resolve) => {
      socket.emit(event, payload, (ack: T) => resolve(ack));
    });
  }

  it('plays a complete match over Socket.IO, rejects illegal moves, reconnects cleanly, and runs rematch', async () => {
    const p1Res = await request(app.getHttpServer())
      .post('/guest/session')
      .send({ displayName: 'Alice' })
      .expect(201);
    const p2Res = await request(app.getHttpServer())
      .post('/guest/session')
      .send({ displayName: 'Bob' })
      .expect(201);

    const roomRes = await request(app.getHttpServer())
      .post('/rooms')
      .set('Authorization', `Bearer ${p1Res.body.accessToken}`)
      .send({})
      .expect(201);

    const joinRes = await request(app.getHttpServer())
      .post('/rooms/join')
      .set('Authorization', `Bearer ${p2Res.body.accessToken}`)
      .send({ code: roomRes.body.code })
      .expect(200);

    const matchId = joinRes.body.activeMatchId as string;
    const s1 = await connectSocket(p1Res.body.accessToken);
    const s2 = await connectSocket(p2Res.body.accessToken);

    try {
      const ack1 = await emitAck<{ ok: boolean }>(s1, 'room:join', { roomCode: roomRes.body.code });
      const ack2 = await emitAck<{ ok: boolean }>(s2, 'room:join', { roomCode: roomRes.body.code });
      expect(ack1.ok).toBe(true);
      expect(ack2.ok).toBe(true);

      // Illegal out-of-turn move by O is rejected
      const badMove = await emitAck<{ ok: boolean; code: string }>(s2, 'game:move', {
        matchId,
        cellIndex: 0,
        expectedMoveNumber: 0,
        idempotencyKey: 'bad-1',
      });
      expect(badMove.ok).toBe(false);
      expect(badMove.code).toBe('NOT_YOUR_TURN');

      // Play X(0), O(3), X(1), O(4)
      const m1Ack = await emitAck<{ ok: boolean }>(s1, 'game:move', {
        matchId,
        cellIndex: 0,
        expectedMoveNumber: 0,
        idempotencyKey: 'move-1',
      });
      expect(m1Ack.ok).toBe(true);
      const m2Ack = await emitAck<{ ok: boolean }>(s2, 'game:move', {
        matchId,
        cellIndex: 3,
        expectedMoveNumber: 1,
        idempotencyKey: 'move-2',
      });
      expect(m2Ack.ok).toBe(true);

      // Disconnect s2 and reconnect -> rehydrates exact version 2
      s2.disconnect();
      const s2Reconnected = await connectSocket(p2Res.body.accessToken);
      const rehydrated = await emitAck<{
        ok: boolean;
        match: { state: { version: number; board: string[] } };
      }>(s2Reconnected, 'room:join', { roomCode: roomRes.body.code });
      expect(rehydrated.ok).toBe(true);
      expect(rehydrated.match.state.version).toBe(2);
      expect(rehydrated.match.state.board[0]).toBe('X');
      expect(rehydrated.match.state.board[3]).toBe('O');

      const m3Ack = await emitAck<{ ok: boolean }>(s1, 'game:move', {
        matchId,
        cellIndex: 1,
        expectedMoveNumber: 2,
        idempotencyKey: 'move-3',
      });
      expect(m3Ack.ok).toBe(true);
      const m4Ack = await emitAck<{ ok: boolean }>(s2Reconnected, 'game:move', {
        matchId,
        cellIndex: 4,
        expectedMoveNumber: 3,
        idempotencyKey: 'move-4',
      });
      expect(m4Ack.ok).toBe(true);
      const winAck = await emitAck<{
        ok: boolean;
        match: { state: { status: string; outcome: string } };
      }>(s1, 'game:move', {
        matchId,
        cellIndex: 2,
        expectedMoveNumber: 4,
        idempotencyKey: 'move-5',
      });

      expect(winAck.ok).toBe(true);
      expect(winAck.match.state.status).toBe('COMPLETED');
      expect(winAck.match.state.outcome).toBe('X_WIN');

      // Rematch flow
      const rem1 = await emitAck<{ ok: boolean; rematchStarted: boolean }>(
        s1,
        'game:rematch:request',
        {
          matchId,
        },
      );
      expect(rem1.rematchStarted).toBe(false);

      const rem2 = await emitAck<{
        ok: boolean;
        rematchStarted: boolean;
        match: { matchId: string; state: { version: number } };
      }>(s2Reconnected, 'game:rematch:request', { matchId });
      expect(rem2.rematchStarted).toBe(true);
      expect(rem2.match.matchId).not.toBe(matchId);
      expect(rem2.match.state.version).toBe(0);

      s2Reconnected.disconnect();
    } finally {
      s1.disconnect();
      s2.disconnect();
    }
  });
});
