import { Injectable, NotFoundException } from '@nestjs/common';
import type { SessionActor } from '../../common/auth/auth.types';
import { PrismaService } from '../../database/prisma.service';
import type { UpdateProfileDto } from './dto/update-profile.dto';

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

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
}
