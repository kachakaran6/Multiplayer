import { Module } from '@nestjs/common';
import { MATCH_COMPLETION_HANDLER } from '../matches/match-completion.interface';
import { StatisticsController } from './statistics.controller';
import { StatisticsService } from './statistics.service';

@Module({
  controllers: [StatisticsController],
  providers: [
    StatisticsService,
    {
      provide: MATCH_COMPLETION_HANDLER,
      useExisting: StatisticsService,
    },
  ],
  exports: [StatisticsService, MATCH_COMPLETION_HANDLER],
})
export class StatisticsModule {}
