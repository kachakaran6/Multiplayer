import { Controller, Get, HttpStatus, Res } from '@nestjs/common';
import { ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';
import type { Response } from 'express';
import { Public } from '../../common/auth/session-auth.guard';
import { loadEnvConfig } from '../../config/env.config';
import { PrismaService } from '../../database/prisma.service';

@ApiTags('Health')
@Public()
@Controller()
export class HealthController {
  constructor(private readonly prisma: PrismaService) {}

  @Get('health')
  @ApiOperation({ summary: 'Process liveness check' })
  @ApiResponse({ status: 200, description: 'Process is alive' })
  getHealth() {
    const config = loadEnvConfig();
    return {
      status: 'ok',
      appName: config.appName,
      uptimeSeconds: Math.floor(process.uptime()),
      timestamp: new Date().toISOString(),
    };
  }

  @Get('ready')
  @ApiOperation({ summary: 'Dependency readiness check (PostgreSQL)' })
  @ApiResponse({ status: 200, description: 'Service and database are ready' })
  @ApiResponse({ status: 503, description: 'Database is not reachable' })
  async getReady(@Res({ passthrough: true }) res: Response) {
    const dbReady = await this.prisma.isHealthy();
    if (!dbReady) {
      res.status(HttpStatus.SERVICE_UNAVAILABLE);
      return {
        status: 'not_ready',
        dependencies: {
          database: 'down',
        },
        timestamp: new Date().toISOString(),
      };
    }

    return {
      status: 'ready',
      dependencies: {
        database: 'up',
      },
      timestamp: new Date().toISOString(),
    };
  }
}
