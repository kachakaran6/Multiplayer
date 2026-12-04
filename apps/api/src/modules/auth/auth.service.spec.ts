import { BadRequestException, HttpException, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InMemoryPrismaService } from '../../../test/in-memory-prisma';
import { AppLoggerService } from '../../common/logger/app-logger.service';
import type { PrismaService } from '../../database/prisma.service';
import type { MailService } from '../mail/mail.service';
import { AuthService } from './auth.service';

describe('AuthService (OTP + JWT rotation)', () => {
  let prisma: InMemoryPrismaService;
  let mailMock: { sendOtpEmail: jest.Mock };
  let authService: AuthService;
  let lastSentOtp = '';

  beforeEach(() => {
    prisma = new InMemoryPrismaService();
    lastSentOtp = '';
    mailMock = {
      sendOtpEmail: jest.fn().mockImplementation(async (payload: { otp: string }) => {
        lastSentOtp = payload.otp;
        return { delivered: true, mode: 'mock' };
      }),
    };
    authService = new AuthService(
      prisma as unknown as PrismaService,
      new JwtService({}),
      mailMock as unknown as MailService,
      new AppLoggerService(),
    );
  });

  it('issues OTP hashed at rest, verifies once, rotates refresh tokens, and revokes on logout', async () => {
    await authService.requestOtp({ email: 'Samira@Example.com' }, '127.0.0.1');
    expect(lastSentOtp).toMatch(/^\d{6}$/);

    const storedChallenges = Object.values(prisma.otpChallenges);
    expect(storedChallenges).toHaveLength(1);
    expect(storedChallenges[0].email).toBe('samira@example.com');
    expect(storedChallenges[0].codeHash).not.toContain(lastSentOtp);

    const verified = await authService.verifyOtp({
      email: 'samira@example.com',
      code: lastSentOtp,
    });

    expect(verified.user.email).toBe('samira@example.com');
    expect(verified.accessToken).toBeTruthy();
    expect(verified.refreshToken).toBeTruthy();

    // Reusing the same OTP must fail
    await expect(
      authService.verifyOtp({ email: 'samira@example.com', code: lastSentOtp }),
    ).rejects.toThrow(BadRequestException);

    // Refresh rotation issues new tokens and invalidates the previous refresh token
    const rotated = await authService.refreshSession({ refreshToken: verified.refreshToken });
    expect(rotated.refreshToken).not.toBe(verified.refreshToken);

    // Replay of old refresh token fails and revokes active sessions
    await expect(
      authService.refreshSession({ refreshToken: verified.refreshToken }),
    ).rejects.toThrow(UnauthorizedException);

    // Subsequent refresh using the rotated token also fails due to theft protection revocation
    await expect(
      authService.refreshSession({ refreshToken: rotated.refreshToken }),
    ).rejects.toThrow(UnauthorizedException);
  });

  it('rejects expired OTP', async () => {
    await authService.requestOtp({ email: 'expired@example.com' });
    const challenge = Object.values(prisma.otpChallenges)[0];
    challenge.expiresAt = new Date(Date.now() - 1000);

    await expect(
      authService.verifyOtp({ email: 'expired@example.com', code: lastSentOtp }),
    ).rejects.toThrow('That code has expired. Request a new one.');
  });

  it('enforces max attempts on invalid OTP guesses', async () => {
    await authService.requestOtp({ email: 'lock@example.com' });
    const wrongOtp = lastSentOtp === '000000' ? '111111' : '000000';

    for (let i = 0; i < 5; i++) {
      await expect(
        authService.verifyOtp({ email: 'lock@example.com', code: wrongOtp }),
      ).rejects.toThrow(BadRequestException);
    }

    // Challenge is now consumed after max attempts
    await expect(
      authService.verifyOtp({ email: 'lock@example.com', code: lastSentOtp }),
    ).rejects.toThrow(BadRequestException);
  });

  it('enforces resend cooldown and supersedes previous challenge once cooldown passes', async () => {
    await authService.requestOtp({ email: 'cool@example.com' });
    const firstOtp = lastSentOtp;

    await expect(authService.requestOtp({ email: 'cool@example.com' })).rejects.toThrow(
      HttpException,
    );

    // Backdate createdAt past cooldown
    const firstChallenge = Object.values(prisma.otpChallenges)[0];
    firstChallenge.createdAt = new Date(Date.now() - 120_000);

    await authService.requestOtp({ email: 'cool@example.com' });
    expect(lastSentOtp).toMatch(/^\d{6}$/);
    const updatedFirst = prisma.otpChallenges[String(firstChallenge.id)];
    expect(updatedFirst.consumedAt).not.toBeNull();

    // First OTP no longer works if different from new OTP
    if (firstOtp !== lastSentOtp) {
      await expect(
        authService.verifyOtp({ email: 'cool@example.com', code: firstOtp }),
      ).rejects.toThrow(BadRequestException);
    }
  });

  it('enforces hourly request rate limit', async () => {
    for (let i = 0; i < 5; i++) {
      await authService.requestOtp({ email: 'limit@example.com' });
      for (const ch of Object.values(prisma.otpChallenges)) {
        ch.createdAt = new Date(Date.now() - 120_000 * (i + 1));
      }
    }

    await expect(authService.requestOtp({ email: 'limit@example.com' })).rejects.toThrow(
      HttpException,
    );
  });

  it('revokes refresh session on logout', async () => {
    await authService.requestOtp({ email: 'logout@example.com' });
    const verified = await authService.verifyOtp({
      email: 'logout@example.com',
      code: lastSentOtp,
    });

    await authService.logout({ refreshToken: verified.refreshToken });

    await expect(
      authService.refreshSession({ refreshToken: verified.refreshToken }),
    ).rejects.toThrow(UnauthorizedException);
  });

  it('accepts static test OTP 123456 only when ENABLE_TEST_OTP=true in non-production', async () => {
    const prevEnv = process.env.NODE_ENV;
    const prevFlag = process.env.ENABLE_TEST_OTP;
    try {
      process.env.NODE_ENV = 'staging';
      process.env.ENABLE_TEST_OTP = 'true';

      await authService.requestOtp({ email: 'qa@example.com' });
      const verified = await authService.verifyOtp({
        email: 'qa@example.com',
        code: '123456',
      });
      expect(verified.user.email).toBe('qa@example.com');
      expect(verified.accessToken).toBeTruthy();
    } finally {
      process.env.NODE_ENV = prevEnv;
      if (prevFlag === undefined) {
        delete process.env.ENABLE_TEST_OTP;
      } else {
        process.env.ENABLE_TEST_OTP = prevFlag;
      }
    }
  });

  it('strictly rejects static test OTP 123456 when NODE_ENV=production even if ENABLE_TEST_OTP=true', async () => {
    const prevEnv = process.env.NODE_ENV;
    const prevFlag = process.env.ENABLE_TEST_OTP;
    try {
      process.env.NODE_ENV = 'production';
      process.env.ENABLE_TEST_OTP = 'true';

      await authService.requestOtp({ email: 'prod-guard@example.com' });
      if (lastSentOtp !== '123456') {
        await expect(
          authService.verifyOtp({
            email: 'prod-guard@example.com',
            code: '123456',
          }),
        ).rejects.toThrow(BadRequestException);
      }
    } finally {
      process.env.NODE_ENV = prevEnv;
      if (prevFlag === undefined) {
        delete process.env.ENABLE_TEST_OTP;
      } else {
        process.env.ENABLE_TEST_OTP = prevFlag;
      }
    }
  });
});
