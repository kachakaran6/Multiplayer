import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import type { JwtAccessPayload, SessionActor } from '../../common/auth/auth.types';
import { hashSecretToken } from '../../common/auth/crypto.util';
import { loadEnvConfig } from '../../config/env.config';
import { PrismaService } from '../../database/prisma.service';
import type { ClaimGuestDto, UpdateProfileDto } from './dto/update-profile.dto';

@Injectable()
export class UsersService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
  ) {}

  async getMe(actor: SessionActor) {
    if (actor.actorType === 'guest') {
      const guest = await this.prisma.guestIdentity.findUnique({ where: { id: actor.id } });
      if (!guest) {
        throw new NotFoundException({ errorCode: 'GUEST_NOT_FOUND', message: 'Guest not found.' });
      }
      return {
        actorType: 'guest' as const,
        id: guest.id,
        displayName: guest.displayName,
        avatarKey: guest.avatarKey,
        expiresAt: guest.expiresAt.toISOString(),
      };
    }

    const user = await this.prisma.user.findUnique({ where: { id: actor.id } });
    if (!user) {
      throw new NotFoundException({ errorCode: 'USER_NOT_FOUND', message: 'User not found.' });
    }
    return {
      actorType: 'user' as const,
      id: user.id,
      email: user.email,
      displayName: user.displayName,
      avatarKey: user.avatarKey,
      emailVerifiedAt: user.emailVerifiedAt?.toISOString() ?? null,
    };
  }

  async updateMe(actor: SessionActor, dto: UpdateProfileDto) {
    const data: { displayName?: string; avatarKey?: string } = {};
    if (dto.displayName !== undefined) {
      data.displayName = dto.displayName.trim();
    }
    if (dto.avatarKey !== undefined) {
      data.avatarKey = dto.avatarKey.trim();
    }

    if (actor.actorType === 'guest') {
      const guest = await this.prisma.guestIdentity.update({
        where: { id: actor.id },
        data,
      });
      return {
        actorType: 'guest' as const,
        id: guest.id,
        displayName: guest.displayName,
        avatarKey: guest.avatarKey,
        expiresAt: guest.expiresAt.toISOString(),
      };
    }

    const user = await this.prisma.user.update({
      where: { id: actor.id },
      data,
    });
    return {
      actorType: 'user' as const,
      id: user.id,
      email: user.email,
      displayName: user.displayName,
      avatarKey: user.avatarKey,
      emailVerifiedAt: user.emailVerifiedAt?.toISOString() ?? null,
    };
  }

  /**
   * Safely attaches server-verified completed matches from a proven guest session
   * to the authenticated registered user without altering ranked Elo or trusting client state.
   */
  async claimGuestHistory(actor: SessionActor, dto: ClaimGuestDto) {
    const config = loadEnvConfig();
    let payload: JwtAccessPayload;
    try {
      payload = await this.jwtService.verifyAsync<JwtAccessPayload>(dto.guestAccessToken, {
        secret: config.jwtAccessSecret,
      });
    } catch {
      throw new BadRequestException({
        errorCode: 'INVALID_GUEST_TOKEN',
        message: 'Could not verify the guest session to link.',
      });
    }

    if (payload.actorType !== 'guest' || !payload.jti) {
      throw new BadRequestException({
        errorCode: 'INVALID_GUEST_TOKEN',
        message: 'Only guest sessions can be linked.',
      });
    }

    const tokenHash = hashSecretToken(payload.jti, config.guestTokenSecret);
    const guest = await this.prisma.guestIdentity.findFirst({
      where: { id: payload.sub, guestTokenHash: tokenHash },
    });
    if (!guest) {
      return { claimedMatches: 0 };
    }

    const claimedMatches = await this.prisma.$transaction(async (tx) => {
      const xRes = await tx.match.updateMany({
        where: {
          status: 'COMPLETED',
          playerXGuestId: guest.id,
          playerXUserId: null,
        },
        data: {
          playerXUserId: actor.id,
          playerXGuestId: null,
        },
      });
      const oRes = await tx.match.updateMany({
        where: {
          status: 'COMPLETED',
          playerOGuestId: guest.id,
          playerOUserId: null,
        },
        data: {
          playerOUserId: actor.id,
          playerOGuestId: null,
        },
      });
      await tx.guestIdentity.update({
        where: { id: guest.id },
        data: { expiresAt: new Date() },
      });
      return xRes.count + oRes.count;
    });

    return { claimedMatches };
  }
}
