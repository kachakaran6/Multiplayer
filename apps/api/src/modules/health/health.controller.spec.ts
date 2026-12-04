import { HttpStatus } from '@nestjs/common';
import type { Response } from 'express';
import { PrismaService } from '../../database/prisma.service';
import { HealthController } from './health.controller';

describe('HealthController', () => {
  it('returns process health status and app name', () => {
    const mockPrisma = { isHealthy: jest.fn() } as unknown as PrismaService;
    const controller = new HealthController(mockPrisma);

    const result = controller.getHealth();
    expect(result.status).toBe('ok');
    expect(result.appName).toBe('Playroom');
    expect(typeof result.uptimeSeconds).toBe('number');
  });

  it('returns ready when database is healthy', async () => {
    const mockPrisma = {
      isHealthy: jest.fn().mockResolvedValue(true),
    } as unknown as PrismaService;
    const controller = new HealthController(mockPrisma);
    const mockRes = { status: jest.fn() } as unknown as Response;

    const result = await controller.getReady(mockRes);
    expect(result.status).toBe('ready');
    expect(result.dependencies.database).toBe('up');
    expect(mockRes.status).not.toHaveBeenCalled();
  });

  it('returns 503 when database is down', async () => {
    const mockPrisma = {
      isHealthy: jest.fn().mockResolvedValue(false),
    } as unknown as PrismaService;
    const controller = new HealthController(mockPrisma);
    const mockRes = { status: jest.fn() } as unknown as Response;

    const result = await controller.getReady(mockRes);
    expect(result.status).toBe('not_ready');
    expect(result.dependencies.database).toBe('down');
    expect(mockRes.status).toHaveBeenCalledWith(HttpStatus.SERVICE_UNAVAILABLE);
  });
});
