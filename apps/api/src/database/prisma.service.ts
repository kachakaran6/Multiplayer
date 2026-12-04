import { Injectable, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import { AppLoggerService } from '../common/logger/app-logger.service';

@Injectable()
export class PrismaService extends PrismaClient implements OnModuleInit, OnModuleDestroy {
  private connected = false;

  constructor(private readonly logger: AppLoggerService) {
    super();
  }

  async onModuleInit(): Promise<void> {
    if (process.env.SKIP_DB_CONNECT === 'true') {
      return;
    }
    try {
      await this.$connect();
      this.connected = true;
    } catch (error) {
      this.connected = false;
      this.logger.warn(
        {
          event: 'database_connect_deferred',
          reason: error instanceof Error ? error.message : 'Connection failed',
        },
        'PrismaService',
      );
    }
  }

  async onModuleDestroy(): Promise<void> {
    if (this.connected) {
      await this.$disconnect();
    }
  }

  async isHealthy(): Promise<boolean> {
    try {
      await this.$queryRaw`SELECT 1`;
      this.connected = true;
      return true;
    } catch {
      this.connected = false;
      return false;
    }
  }
}
