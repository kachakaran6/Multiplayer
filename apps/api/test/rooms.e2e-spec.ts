import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/database/prisma.service';
import { InMemoryPrismaService } from './in-memory-prisma';

describe('Rooms & Deep Links (e2e)', () => {
  let app: INestApplication;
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
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  it('creates room, joins by deep link code, rejects third player, and serves /join fallback', async () => {
    const hostRes = await request(app.getHttpServer())
      .post('/guest/session')
      .send({ displayName: 'Host' })
      .expect(201);
    const guestRes = await request(app.getHttpServer())
      .post('/guest/session')
      .send({ displayName: 'Guest' })
      .expect(201);
    const thirdRes = await request(app.getHttpServer())
      .post('/guest/session')
      .send({ displayName: 'Third' })
      .expect(201);

    const createRes = await request(app.getHttpServer())
      .post('/rooms')
      .set('Authorization', `Bearer ${hostRes.body.accessToken}`)
      .send({ gameKey: 'tic-tac-toe' })
      .expect(201);

    const code = createRes.body.code as string;
    expect(code).toHaveLength(6);
    expect(createRes.body.status).toBe('WAITING');

    const fallbackHtml = await request(app.getHttpServer()).get(`/join/${code}`).expect(200);
    expect(fallbackHtml.text).toContain(code);

    const joinRes = await request(app.getHttpServer())
      .post('/rooms/join')
      .set('Authorization', `Bearer ${guestRes.body.accessToken}`)
      .send({ code: createRes.body.inviteUri })
      .expect(200);

    expect(joinRes.body.status).toBe('ACTIVE');
    expect(joinRes.body.players).toHaveLength(2);
    expect(joinRes.body.activeMatchId).toBeTruthy();

    await request(app.getHttpServer())
      .post('/rooms/join')
      .set('Authorization', `Bearer ${thirdRes.body.accessToken}`)
      .send({ code })
      .expect(409);
  });
});
