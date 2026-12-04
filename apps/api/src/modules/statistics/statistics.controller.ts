import { Controller, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { SessionActor } from '../../common/auth/auth.types';
import { CurrentActor, RequireRegistered } from '../../common/auth/session-auth.guard';
import { StatisticsService } from './statistics.service';

@ApiTags('Statistics')
@ApiBearerAuth()
@Controller('games/tic-tac-toe/stats')
export class StatisticsController {
  constructor(private readonly statisticsService: StatisticsService) {}

  @RequireRegistered()
  @Get()
  @ApiOperation({ summary: 'Get registered player statistics for Tic Tac Toe' })
  getMyStats(@CurrentActor() actor: SessionActor) {
    return this.statisticsService.getTicTacToeStats(actor.id);
  }
}
