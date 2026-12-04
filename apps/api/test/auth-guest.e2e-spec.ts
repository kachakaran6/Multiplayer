import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/database/prisma.service';
import { MailService } from '../src/modules/mail/mail.service';
import { InMemoryPrismaService } from './in-memory-prisma';

describe('Guest & Email OTP Auth (e2e)', () => {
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

  it('creates guest session, reads/updates /me, and blocks unauthenticated /me', async () => {
    await request(app.getHttpServer()).get('/me').expect(401);

    const guestRes = await request(app.getHttpServer())
      .post('/guest/session')
      .send({ displayName: 'QuickGuest' })
      .expect(201);

    expect(guestRes.body.actorType).toBe('guest');
    expect(guestRes.body.displayName).toBe('QuickGuest');
    expect(guestRes.body.accessToken).toBeDefined();

    const meRes = await request(app.getHttpServer())
      .get('/me')
      .set('Authorization', `Bearer ${guestRes.body.accessToken}`)
      .expect(200);
    expect(meRes.body.displayName).toBe('QuickGuest');

    const patchRes = await request(app.getHttpServer())
      .patch('/me')
      .set('Authorization', `Bearer ${guestRes.body.accessToken}`)
      .send({ displayName: 'RenamedGuest' })
      .expect(200);
    expect(patchRes.body.displayName).toBe('RenamedGuest');
  });

  it('completes OTP request -> verify -> /me -> refresh -> logout lifecycle', async () => {
    const reqOtp = await request(app.getHttpServer())
      .post('/auth/otp/request')
      .send({ email: 'PlayerOne@Example.com' })
      .expect(200);

    expect(reqOtp.body.otp).toBeUndefined();
    expect(capturedOtp).toMatch(/^\d{6}$/);

    const verifyRes = await request(app.getHttpServer())
      .post('/auth/otp/verify')
      .send({ email: 'playerone@example.com', code: capturedOtp })
      .expect(200);

    expect(verifyRes.body.user.email).toBe('playerone@example.com');
    const { accessToken, refreshToken } = verifyRes.body;

    const meRes = await request(app.getHttpServer())
      .get('/me')
      .set('Authorization', `Bearer ${accessToken}`)
      .expect(200);
    expect(meRes.body.actorType).toBe('user');
    expect(meRes.body.email).toBe('playerone@example.com');

    const refreshRes = await request(app.getHttpServer())
      .post('/auth/refresh')
      .send({ refreshToken })
      .expect(200);
    expect(refreshRes.body.refreshToken).not.toBe(refreshToken);

    await request(app.getHttpServer())
      .post('/auth/logout')
      .send({ refreshToken: refreshRes.body.refreshToken })
      .expect(200);

    await request(app.getHttpServer())
      .post('/auth/refresh')
      .send({ refreshToken: refreshRes.body.refreshToken })
      .expect(401);
  });
});
