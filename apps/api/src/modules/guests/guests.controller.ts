import { Body, Controller, Post } from '@nestjs/common';
import { ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/auth/session-auth.guard';
import { CreateGuestSessionDto } from './dto/create-guest-session.dto';
import { GuestsService } from './guests.service';

@ApiTags('Guest')
@Controller('guest')
export class GuestsController {
  constructor(private readonly guestsService: GuestsService) {}

  @Public()
  @Post('session')
  @ApiOperation({ summary: 'Create an ephemeral guest session' })
  @ApiResponse({ status: 201, description: 'Guest session issued' })
  createGuestSession(@Body() dto: CreateGuestSessionDto) {
    return this.guestsService.createSession(dto);
  }
}
