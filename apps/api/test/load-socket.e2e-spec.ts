import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { io, type Socket } from 'socket.io-client';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/database/prisma.service';
import { InMemoryPrismaService } from './in-memory-prisma';

describe('Concurrent Socket.IO Load & Lifecycle (e2e)', () => {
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

  it('handles 8 concurrent rooms (16 sockets) completing matches cleanly', async () => {
    const roomCount = 8;
    const runs = Array.from({ length: roomCount }, async (_, idx) => {
      const p1 = await request(app.getHttpServer())
        .post('/guest/session')
        .send({ displayName: `LoadX${idx}` })
        .expect(201);
      const p2 = await request(app.getHttpServer())
        .post('/guest/session')
        .send({ displayName: `LoadO${idx}` })
        .expect(201);

      const created = await request(app.getHttpServer())
        .post('/rooms')
        .set('Authorization', `Bearer ${p1.body.accessToken}`)
        .send({})
        .expect(201);
      const joined = await request(app.getHttpServer())
        .post('/rooms/join')
        .set('Authorization', `Bearer ${p2.body.accessToken}`)
        .send({ code: created.body.code })
        .expect(200);

      const matchId = joined.body.activeMatchId as string;
      const s1 = await connectSocket(p1.body.accessToken);
      const s2 = await connectSocket(p2.body.accessToken);
      try {
        await emitAck(s1, 'room:join', { roomCode: created.body.code });
        await emitAck(s2, 'room:join', { roomCode: created.body.code });

        const moves = [
          { sock: s1, cell: 0, ver: 0, key: `r${idx}-m0` },
          { sock: s2, cell: 3, ver: 1, key: `r${idx}-m1` },
          { sock: s1, cell: 1, ver: 2, key: `r${idx}-m2` },
          { sock: s2, cell: 4, ver: 3, key: `r${idx}-m3` },
          { sock: s1, cell: 2, ver: 4, key: `r${idx}-m4` },
        ];
        let lastAck: { ok: boolean; match?: { state: { outcome: string } } } = { ok: false };
        for (const m of moves) {
          lastAck = await emitAck(m.sock, 'game:move', {
            matchId,
            cellIndex: m.cell,
            expectedMoveNumber: m.ver,
            idempotencyKey: m.key,
          });
          expect(lastAck.ok).toBe(true);
        }
        expect(lastAck.match?.state.outcome).toBe('X_WIN');
      } finally {
        s1.disconnect();
        s2.disconnect();
      }
    });

    await Promise.all(runs);
  });
});
