import {
  BadRequestException,
  HttpException,
  HttpStatus,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import type { StringValue } from 'ms';
import {
  generateNumericOtp,
  generateOpaqueToken,
  hashOtpCode,
  hashSecretToken,
  verifyOtpHash,
} from '../../common/auth/crypto.util';
import { AppLoggerService } from '../../common/logger/app-logger.service';
import { loadEnvConfig } from '../../config/env.config';
import { PrismaService } from '../../database/prisma.service';
import { MailService } from '../mail/mail.service';
import type { LogoutDto, RefreshTokenDto, RequestOtpDto, VerifyOtpDto } from './dto/auth.dto';

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
    private readonly mailService: MailService,
    private readonly logger: AppLoggerService,
  ) {}

  async requestOtp(dto: RequestOtpDto, requestIp?: string) {
    const config = loadEnvConfig();
    const email = dto.email.trim().toLowerCase();
    const now = new Date();
    const oneHourAgo = new Date(now.getTime() - 60 * 60 * 1000);

    const recentRequests = await this.prisma.otpChallenge.count({
      where: {
        email,
        purpose: 'AUTH',
        createdAt: { gte: oneHourAgo },
      },
    });

    if (recentRequests >= config.otpMaxRequestsPerHour) {
      throw new HttpException(
        {
          errorCode: 'OTP_RATE_LIMITED',
          message: 'Too many verification requests. Wait a little while before trying again.',
        },
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    const latestChallenge = await this.prisma.otpChallenge.findFirst({
      where: { email, purpose: 'AUTH' },
      orderBy: { createdAt: 'desc' },
    });

    if (latestChallenge) {
      const elapsedSeconds = (now.getTime() - latestChallenge.createdAt.getTime()) / 1000;
      if (elapsedSeconds < config.otpResendCooldownSeconds) {
        const waitSeconds = Math.ceil(config.otpResendCooldownSeconds - elapsedSeconds);
        throw new HttpException(
          {
            errorCode: 'OTP_RESEND_COOLDOWN',
            message: `Please wait ${waitSeconds}s before requesting another code.`,
            retryAfterSeconds: waitSeconds,
          },
          HttpStatus.TOO_MANY_REQUESTS,
        );
      }
    }

    const otp = generateNumericOtp(6);
    const codeHash = hashOtpCode(otp, config.jwtAccessSecret);
    const expiresAt = new Date(now.getTime() + config.otpTtlSeconds * 1000);

    await this.prisma.$transaction(async (tx) => {
      await tx.otpChallenge.updateMany({
        where: {
          email,
          purpose: 'AUTH',
          consumedAt: null,
        },
        data: {
          consumedAt: now,
        },
      });

      await tx.otpChallenge.create({
        data: {
          email,
          codeHash,
          purpose: 'AUTH',
          expiresAt,
          requestIp: requestIp || null,
        },
      });
    });

    await this.mailService.sendOtpEmail({
      to: email,
      otp,
      expiryMinutes: Math.max(1, Math.round(config.otpTtlSeconds / 60)),
    });

    this.logger.log({ event: 'otp_requested' }, 'AuthService');

    return {
      message: 'If that email can receive mail, a verification code has been sent.',
      expiresInSeconds: config.otpTtlSeconds,
      resendAfterSeconds: config.otpResendCooldownSeconds,
    };
  }

  async verifyOtp(dto: VerifyOtpDto) {
    const config = loadEnvConfig();
    const email = dto.email.trim().toLowerCase();
    const now = new Date();

    const challenge = await this.prisma.otpChallenge.findFirst({
      where: {
        email,
        purpose: 'AUTH',
        consumedAt: null,
      },
      orderBy: { createdAt: 'desc' },
    });

    if (!challenge) {
      throw new BadRequestException({
        errorCode: 'OTP_INVALID',
        message: "That code isn't correct. Request a new one and try again.",
      });
    }

    if (challenge.expiresAt <= now) {
      throw new BadRequestException({
        errorCode: 'OTP_EXPIRED',
        message: 'That code has expired. Request a new one.',
      });
    }

    if (challenge.attemptCount >= config.otpMaxAttempts) {
      throw new HttpException(
        {
          errorCode: 'OTP_MAX_ATTEMPTS',
          message: 'Too many incorrect attempts. Request a new code.',
        },
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    const submittedCode = dto.code.trim();
    const isTestOtpMatch =
      config.nodeEnv !== 'production' &&
      config.enableTestOtp &&
      submittedCode === config.testOtpCode;
    const valid =
      isTestOtpMatch || verifyOtpHash(submittedCode, challenge.codeHash, config.jwtAccessSecret);
    if (!valid) {
      const updated = await this.prisma.otpChallenge.update({
        where: { id: challenge.id },
        data: { attemptCount: { increment: 1 } },
      });

      if (updated.attemptCount >= config.otpMaxAttempts) {
        await this.prisma.otpChallenge.update({
          where: { id: challenge.id },
          data: { consumedAt: now },
        });
      }

      throw new BadRequestException({
        errorCode: 'OTP_MISMATCH',
        message: "That code isn't correct. Try again.",
      });
    }

    const user = await this.prisma.$transaction(async (tx) => {
      const consumed = await tx.otpChallenge.updateMany({
        where: {
          id: challenge.id,
          consumedAt: null,
        },
        data: { consumedAt: now },
      });

      if (consumed.count !== 1) {
        throw new BadRequestException({
          errorCode: 'OTP_ALREADY_USED',
          message: 'That code has already been used. Request a new one.',
        });
      }

      const existing = await tx.user.findUnique({ where: { email } });
      if (existing) {
        return tx.user.update({
          where: { id: existing.id },
          data: { emailVerifiedAt: existing.emailVerifiedAt ?? now },
        });
      }

      const fallbackDisplay = this.deriveDisplayNameFromEmail(email);
      return tx.user.create({
        data: {
          email,
          emailVerifiedAt: now,
          displayName: fallbackDisplay,
          avatarKey: 'default',
        },
      });
    });

    const tokens = await this.issueSessionTokens(user.id);
    this.logger.log({ event: 'otp_verified', userId: user.id }, 'AuthService');

    return {
      user: {
        id: user.id,
        email: user.email,
        displayName: user.displayName,
        avatarKey: user.avatarKey,
      },
      ...tokens,
    };
  }

  async refreshSession(dto: RefreshTokenDto) {
    const config = loadEnvConfig();
    let payload: { sub: string; jti: string; typ: string };

    try {
      payload = await this.jwtService.verifyAsync(dto.refreshToken, {
        secret: config.jwtRefreshSecret,
      });
    } catch {
      throw new UnauthorizedException({
        errorCode: 'INVALID_REFRESH_TOKEN',
        message: 'Your session has expired. Please sign in again.',
      });
    }

    if (payload.typ !== 'refresh' || !payload.jti) {
      throw new UnauthorizedException({
        errorCode: 'INVALID_REFRESH_TOKEN',
        message: 'Your session is invalid. Please sign in again.',
      });
    }

    const tokenHash = hashSecretToken(payload.jti, config.jwtRefreshSecret);
    const session = await this.prisma.refreshSession.findUnique({
      where: { tokenHash },
      include: { user: true },
    });

    if (!session) {
      throw new UnauthorizedException({
        errorCode: 'SESSION_NOT_FOUND',
        message: 'Your session has expired. Please sign in again.',
      });
    }

    if (session.revokedAt) {
      // Reuse of a rotated/revoked refresh token revokes all active sessions for safety.
      await this.prisma.refreshSession.updateMany({
        where: { userId: session.userId, revokedAt: null },
        data: { revokedAt: new Date() },
      });
      throw new UnauthorizedException({
        errorCode: 'REFRESH_TOKEN_REUSED',
        message: 'Session security check failed. Please sign in again.',
      });
    }

    if (session.expiresAt <= new Date()) {
      throw new UnauthorizedException({
        errorCode: 'REFRESH_TOKEN_EXPIRED',
        message: 'Your session has expired. Please sign in again.',
      });
    }

    const tokens = await this.prisma.$transaction(async (tx) => {
      const revoked = await tx.refreshSession.updateMany({
        where: { id: session.id, revokedAt: null },
        data: { revokedAt: new Date() },
      });

      if (revoked.count !== 1) {
        throw new UnauthorizedException({
          errorCode: 'REFRESH_TOKEN_REUSED',
          message: 'Please sign in again.',
        });
      }

      return this.createRefreshAndAccessTokens(tx, session.userId);
    });

    return {
      user: {
        id: session.user.id,
        email: session.user.email,
        displayName: session.user.displayName,
        avatarKey: session.user.avatarKey,
      },
      ...tokens,
    };
  }

  async logout(dto: LogoutDto) {
    const config = loadEnvConfig();
    try {
      const payload = await this.jwtService.verifyAsync<{ jti?: string }>(dto.refreshToken, {
        secret: config.jwtRefreshSecret,
      });
      if (payload.jti) {
        const tokenHash = hashSecretToken(payload.jti, config.jwtRefreshSecret);
        await this.prisma.refreshSession.updateMany({
          where: { tokenHash, revokedAt: null },
          data: { revokedAt: new Date() },
        });
      }
    } catch {
      // Logout remains idempotent even if token is already expired.
    }

    return { loggedOut: true };
  }

  private async issueSessionTokens(userId: string) {
    return this.prisma.$transaction((tx) => this.createRefreshAndAccessTokens(tx, userId));
  }

  private async createRefreshAndAccessTokens(
    tx: Pick<PrismaService, 'refreshSession'>,
    userId: string,
  ) {
    const config = loadEnvConfig();
    const rawRefreshId = generateOpaqueToken(32);
    const tokenHash = hashSecretToken(rawRefreshId, config.jwtRefreshSecret);
    const refreshExpiresAt = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000);

    await tx.refreshSession.create({
      data: {
        userId,
        tokenHash,
        expiresAt: refreshExpiresAt,
      },
    });

    const accessToken = await this.jwtService.signAsync(
      {
        sub: userId,
        actorType: 'user' as const,
      },
      {
        secret: config.jwtAccessSecret,
        expiresIn: config.jwtAccessTtl as StringValue,
      },
    );

    const refreshToken = await this.jwtService.signAsync(
      {
        sub: userId,
        jti: rawRefreshId,
        typ: 'refresh',
      },
      {
        secret: config.jwtRefreshSecret,
        expiresIn: config.jwtRefreshTtl as StringValue,
      },
    );

    return {
      accessToken,
      refreshToken,
      accessTokenTtl: config.jwtAccessTtl,
    };
  }

  private deriveDisplayNameFromEmail(email: string): string {
    const local = email.split('@')[0] || 'Player';
    const cleaned = local.replace(/[^a-zA-Z0-9_ ]/g, '').trim();
    if (cleaned.length >= 2) {
      return cleaned.slice(0, 20);
    }
    return 'Player';
  }
}
