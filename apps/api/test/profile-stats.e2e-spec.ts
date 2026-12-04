import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/database/prisma.service';
import { MailService } from '../src/modules/mail/mail.service';
import { InMemoryPrismaService } from './in-memory-prisma';

describe('Profile, Stats, History & Safe Guest Claim (e2e)', () => {
  let app: INestApplication;
  let prisma: InMemoryPrismaService;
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
  });

  afterAll(async () => {
    await app.close();
  });

  async function registerUser(email: string): Promise<{ accessToken: string; userId: string }> {
    await request(app.getHttpServer()).post('/auth/otp/request').send({ email }).expect(200);
    const res = await request(app.getHttpServer())
      .post('/auth/otp/verify')
      .send({ email, code: capturedOtp })
      .expect(200);
    return { accessToken: res.body.accessToken, userId: res.body.user.id };
  }

  it('blocks guest from /games/tic-tac-toe/stats and /matches, and claims verified guest match on upgrade', async () => {
    const guest1 = await request(app.getHttpServer())
      .post('/guest/session')
      .send({ displayName: 'CasualOne' })
      .expect(201);

    await request(app.getHttpServer())
      .get('/games/tic-tac-toe/stats')
      .set('Authorization', `Bearer ${guest1.body.accessToken}`)
      .expect(403);

    await request(app.getHttpServer())
      .get('/matches')
      .set('Authorization', `Bearer ${guest1.body.accessToken}`)
      .expect(403);

    const guest2 = await request(app.getHttpServer())
      .post('/guest/session')
      .send({ displayName: 'CasualTwo' })
      .expect(201);

    // Seed a completed casual match for guest1
    const room = await request(app.getHttpServer())
      .post('/rooms')
      .set('Authorization', `Bearer ${guest1.body.accessToken}`)
      .send({})
      .expect(201);
    const join = await request(app.getHttpServer())
      .post('/rooms/join')
      .set('Authorization', `Bearer ${guest2.body.accessToken}`)
      .send({ code: room.body.code })
      .expect(200);

    prisma.matches[join.body.activeMatchId].status = 'COMPLETED';
    prisma.matches[join.body.activeMatchId].result = 'X_WIN';
    prisma.matches[join.body.activeMatchId].completedAt = new Date();

    const user = await registerUser('upgraded@example.com');
    const claimRes = await request(app.getHttpServer())
      .post('/me/claim-guest')
      .set('Authorization', `Bearer ${user.accessToken}`)
      .send({ guestAccessToken: guest1.body.accessToken })
      .expect(200);

    expect(claimRes.body.claimedMatches).toBe(1);

    const historyRes = await request(app.getHttpServer())
      .get('/matches')
      .set('Authorization', `Bearer ${user.accessToken}`)
      .expect(200);
    expect(historyRes.body.total).toBe(1);

    // Casual claimed match does not give ranked Elo
    const statsRes = await request(app.getHttpServer())
      .get('/games/tic-tac-toe/stats')
      .set('Authorization', `Bearer ${user.accessToken}`)
      .expect(200);
    expect(statsRes.body.gamesPlayed).toBe(0);
    expect(statsRes.body.rating).toBe(1000);
  });
});
