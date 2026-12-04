import { Controller, Get, Headers, Query } from '@nestjs/common';
import { ApiOperation, ApiQuery, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/auth/session-auth.guard';
import { LeaderboardsService } from './leaderboards.service';

@ApiTags('Leaderboards')
@Public()
@Controller('leaderboards')
export class LeaderboardsController {
  constructor(private readonly leaderboardsService: LeaderboardsService) {}

  @Get('global')
  @ApiOperation({ summary: 'Get paginated global platform leaderboard (Tic Tac Toe in V1)' })
  @ApiQuery({ name: 'page', required: false, example: 1 })
  @ApiQuery({ name: 'limit', required: false, example: 20 })
  async getGlobal(
    @Headers('authorization') authHeader?: string,
    @Query('page') page?: string,
    @Query('limit') limit?: string,
  ) {
    const currentUserId = await this.leaderboardsService.extractOptionalUserId(authHeader);
    return this.leaderboardsService.getLeaderboard({
      boardKey: 'global',
      page: Number(page) || 1,
      limit: Number(limit) || 20,
      currentUserId,
    });
  }

  @Get('tic-tac-toe')
  @ApiOperation({ summary: 'Get paginated Tic Tac Toe leaderboard' })
  @ApiQuery({ name: 'page', required: false, example: 1 })
  @ApiQuery({ name: 'limit', required: false, example: 20 })
  async getTicTacToe(
    @Headers('authorization') authHeader?: string,
    @Query('page') page?: string,
    @Query('limit') limit?: string,
  ) {
    const currentUserId = await this.leaderboardsService.extractOptionalUserId(authHeader);
    return this.leaderboardsService.getLeaderboard({
      boardKey: 'tic-tac-toe',
      page: Number(page) || 1,
      limit: Number(limit) || 20,
      currentUserId,
    });
  }
}
