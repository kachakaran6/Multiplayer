import { Global, Module } from '@nestjs/common';
import { AppLoggerService } from '../common/logger/app-logger.service';
import { PrismaService } from './prisma.service';

@Global()
@Module({
  providers: [AppLoggerService, PrismaService],
  exports: [AppLoggerService, PrismaService],
})
export class DatabaseModule {}
