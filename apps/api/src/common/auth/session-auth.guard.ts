import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
  SetMetadata,
  UnauthorizedException,
  createParamDecorator,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import type { Request } from 'express';
import { loadEnvConfig } from '../../config/env.config';
import { PrismaService } from '../../database/prisma.service';
import type { JwtAccessPayload, SessionActor } from './auth.types';
import { hashSecretToken } from './crypto.util';

export const IS_PUBLIC_KEY = 'isPublic';
export const REQUIRE_REGISTERED_KEY = 'requireRegistered';

export const Public = () => SetMetadata(IS_PUBLIC_KEY, true);
export const RequireRegistered = () => SetMetadata(REQUIRE_REGISTERED_KEY, true);

export interface AuthenticatedRequest extends Request {
  actor?: SessionActor;
}

export const CurrentActor = createParamDecorator(
  (_data: unknown, ctx: ExecutionContext): SessionActor => {
    const req = ctx.switchToHttp().getRequest<AuthenticatedRequest>();
    if (!req.actor) {
      throw new UnauthorizedException({
        errorCode: 'UNAUTHORIZED',
        message: 'Authentication required.',
      });
    }
    return req.actor;
  },
);

@Injectable()
export class SessionAuthGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly jwtService: JwtService,
    private readonly prisma: PrismaService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) {
      return true;
    }

    const req = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new UnauthorizedException({
        errorCode: 'MISSING_TOKEN',
        message: 'Your session is missing or expired. Please sign in again.',
      });
    }

    const token = authHeader.slice(7).trim();
    const config = loadEnvConfig();

    let payload: JwtAccessPayload;
    try {
      payload = await this.jwtService.verifyAsync<JwtAccessPayload>(token, {
        secret: config.jwtAccessSecret,
      });
    } catch {
      throw new UnauthorizedException({
        errorCode: 'INVALID_TOKEN',
        message: 'Your session has expired. Please sign in again.',
      });
    }

    if (payload.actorType === 'user') {
      const user = await this.prisma.user.findUnique({ where: { id: payload.sub } });
      if (!user) {
        throw new UnauthorizedException({
          errorCode: 'SESSION_NOT_FOUND',
          message: 'Account session is no longer valid.',
        });
      }
      req.actor = {
        actorType: 'user',
        id: user.id,
        displayName: user.displayName,
        avatarKey: user.avatarKey,
        email: user.email,
      };
    } else if (payload.actorType === 'guest') {
      if (!payload.jti) {
        throw new UnauthorizedException({
          errorCode: 'INVALID_GUEST_TOKEN',
          message: 'Guest session is invalid.',
        });
      }
      const tokenHash = hashSecretToken(payload.jti, config.guestTokenSecret);
      const guest = await this.prisma.guestIdentity.findFirst({
        where: {
          id: payload.sub,
          guestTokenHash: tokenHash,
          expiresAt: { gt: new Date() },
        },
      });
      if (!guest) {
        throw new UnauthorizedException({
          errorCode: 'GUEST_EXPIRED',
          message: 'Guest session has expired.',
        });
      }
      req.actor = {
        actorType: 'guest',
        id: guest.id,
        displayName: guest.displayName,
        avatarKey: guest.avatarKey,
      };
    } else {
      throw new UnauthorizedException({
        errorCode: 'INVALID_ACTOR',
        message: 'Unsupported session type.',
      });
    }

    const requireRegistered = this.reflector.getAllAndOverride<boolean>(REQUIRE_REGISTERED_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (requireRegistered && req.actor.actorType !== 'user') {
      throw new ForbiddenException({
        errorCode: 'REGISTERED_ACCOUNT_REQUIRED',
        message: 'Create a free account to access this feature.',
      });
    }

    return true;
  }
}
