import { Controller, Get } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/auth/session-auth.guard';
import { PrismaService } from '../../database/prisma.service';

@ApiTags('Games')
@Controller('games')
export class GamesController {
  constructor(private readonly prisma: PrismaService) {}

  @Public()
  @Get()
  @ApiOperation({ summary: 'List supported games' })
  async listGames() {
    const games = await this.prisma.gameDefinition.findMany({
      where: { enabled: true },
    });
    if (games.length === 0) {
      return {
        items: [
          {
            key: 'tic-tac-toe',
            displayName: 'Tic Tac Toe',
            enabled: true,
            rankingEnabled: true,
            rulesVersion: 1,
          },
        ],
      };
    }
    return { items: games };
  }
}
