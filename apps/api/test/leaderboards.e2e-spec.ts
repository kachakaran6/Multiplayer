import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/database/prisma.service';
import { MailService } from '../src/modules/mail/mail.service';
import { MatchesService } from '../src/modules/matches/matches.service';
import { InMemoryPrismaService } from './in-memory-prisma';

describe('Leaderboards (e2e)', () => {
  let app: INestApplication;
  let prisma: InMemoryPrismaService;
  let matchesService: MatchesService;
  let capturedOtp = '';

  beforeAll(async () => {
    process.env.SKIP_DB_CONNECT = 'true';
    prisma = new InMemoryPrismaService();
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(PrismaService)
      .useValue(prisma)
      .overrideProvider(MailService)
      .useValue({
        sendOtpEmail: jest.fn().mockImplementation(async (payload: { otp: string }) => {
          capturedOtp = payload.otp;
          return { delivered: true, mode: 'test' };
        }),
      })
      .compile();

    app = moduleRef.createNestApplication();
    app.useGlobalPipes(
      new ValidationPipe({
        whitelist: true,
        forbidNonWhitelisted: true,
        transform: true,
      }),
    );
    await app.init();
    matchesService = moduleRef.get(MatchesService);
  });

  afterAll(async () => {
    await app.close();
  });

  async function registerUser(email: string) {
    await request(app.getHttpServer()).post('/auth/otp/request').send({ email }).expect(200);
    const res = await request(app.getHttpServer())
      .post('/auth/otp/verify')
      .send({ email, code: capturedOtp })
      .expect(200);
    return {
      accessToken: res.body.accessToken as string,
      userId: res.body.user.id as string,
    };
  }

  it('updates Elo on completed ranked match, excludes guests, and returns global + tic-tac-toe boards without email', async () => {
    const p1 = await registerUser('ranked1@example.com');
    const p2 = await registerUser('ranked2@example.com');
    const guest = await request(app.getHttpServer())
      .post('/guest/session')
      .send({ displayName: 'UnrankedGuest' })
      .expect(201);

    const roomRes = await request(app.getHttpServer())
      .post('/rooms')
      .set('Authorization', `Bearer ${p1.accessToken}`)
      .send({})
      .expect(201);

    const joinRes = await request(app.getHttpServer())
      .post('/rooms/join')
      .set('Authorization', `Bearer ${p2.accessToken}`)
      .send({ code: roomRes.body.code })
      .expect(200);

    const matchId = joinRes.body.activeMatchId as string;

    // Play X(0), O(3), X(1), O(4), X(2)
    await matchesService.submitMove(
      { actorType: 'user', id: p1.userId, displayName: 'p1', avatarKey: 'default' },
      { matchId, cellIndex: 0, expectedMoveNumber: 0, idempotencyKey: 'e-1' },
    );
    await matchesService.submitMove(
      { actorType: 'user', id: p2.userId, displayName: 'p2', avatarKey: 'default' },
      { matchId, cellIndex: 3, expectedMoveNumber: 1, idempotencyKey: 'e-2' },
    );
    await matchesService.submitMove(
      { actorType: 'user', id: p1.userId, displayName: 'p1', avatarKey: 'default' },
      { matchId, cellIndex: 1, expectedMoveNumber: 2, idempotencyKey: 'e-3' },
    );
    await matchesService.submitMove(
      { actorType: 'user', id: p2.userId, displayName: 'p2', avatarKey: 'default' },
      { matchId, cellIndex: 4, expectedMoveNumber: 3, idempotencyKey: 'e-4' },
    );
    await matchesService.submitMove(
      { actorType: 'user', id: p1.userId, displayName: 'p1', avatarKey: 'default' },
      { matchId, cellIndex: 2, expectedMoveNumber: 4, idempotencyKey: 'e-5' },
    );

    const globalRes = await request(app.getHttpServer())
      .get('/leaderboards/global')
      .set('Authorization', `Bearer ${p2.accessToken}`)
      .expect(200);

    expect(globalRes.body.total).toBe(2);
    expect(globalRes.body.items[0].rating).toBe(1016);
    expect(globalRes.body.items[1].rating).toBe(984);
    expect(globalRes.body.myEntry.rank).toBe(2);
    expect(JSON.stringify(globalRes.body)).not.toContain('ranked1@example.com');
    expect(JSON.stringify(globalRes.body)).not.toContain('UnrankedGuest');

    const tttRes = await request(app.getHttpServer())
      .get('/leaderboards/tic-tac-toe')
      .set('Authorization', `Bearer ${guest.body.accessToken}`)
      .expect(200);
    expect(tttRes.body.total).toBe(2);
    expect(tttRes.body.myEntry).toBeNull();
  });
});
