import { Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { randomInt } from 'crypto';
import { generateOpaqueToken, hashSecretToken } from '../../common/auth/crypto.util';
import { loadEnvConfig } from '../../config/env.config';
import { PrismaService } from '../../database/prisma.service';
import type { CreateGuestSessionDto } from './dto/create-guest-session.dto';

@Injectable()
export class GuestsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
  ) {}

  async createSession(dto: CreateGuestSessionDto) {
    const config = loadEnvConfig();
    const rawToken = generateOpaqueToken(32);
    const tokenHash = hashSecretToken(rawToken, config.guestTokenSecret);
    const expiresAt = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000);
    const fallbackName = `Guest ${randomInt(1000, 9999)}`;
    const displayName = dto.displayName?.trim() || fallbackName;

    const guest = await this.prisma.guestIdentity.create({
      data: {
        guestTokenHash: tokenHash,
        displayName,
        avatarKey: 'guest',
        expiresAt,
      },
    });

    const accessToken = await this.jwtService.signAsync(
      {
        sub: guest.id,
        actorType: 'guest' as const,
        jti: rawToken,
      },
      {
        secret: config.jwtAccessSecret,
        expiresIn: '30d',
      },
    );

    return {
      actorType: 'guest' as const,
      id: guest.id,
      displayName: guest.displayName,
      avatarKey: guest.avatarKey,
      accessToken,
      expiresAt: guest.expiresAt.toISOString(),
    };
  }
}
