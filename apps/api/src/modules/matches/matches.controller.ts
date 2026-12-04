import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiQuery, ApiTags } from '@nestjs/swagger';
import type { SessionActor } from '../../common/auth/auth.types';
import { CurrentActor, RequireRegistered } from '../../common/auth/session-auth.guard';
import { MatchesService } from './matches.service';

@ApiTags('Matches')
@ApiBearerAuth()
@Controller('matches')
export class MatchesController {
  constructor(private readonly matchesService: MatchesService) {}

  @RequireRegistered()
  @Get()
  @ApiOperation({ summary: 'List paginated completed matches for registered player' })
  @ApiQuery({ name: 'page', required: false, example: 1 })
  @ApiQuery({ name: 'limit', required: false, example: 20 })
  listMatches(
    @CurrentActor() actor: SessionActor,
    @Query('page') page?: string,
    @Query('limit') limit?: string,
  ) {
    return this.matchesService.listMatchesForUser(actor, Number(page) || 1, Number(limit) || 20);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get canonical match state by ID (participants only)' })
  getMatch(@CurrentActor() actor: SessionActor, @Param('id') id: string) {
    return this.matchesService.getMatchForActor(actor, id);
  }
}
