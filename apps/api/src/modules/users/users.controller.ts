import { Body, Controller, Get, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { SessionActor } from '../../common/auth/auth.types';
import { CurrentActor } from '../../common/auth/session-auth.guard';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { UsersService } from './users.service';

@ApiTags('Profile')
@ApiBearerAuth()
@Controller('me')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get()
  @ApiOperation({ summary: 'Get current guest or registered user profile' })
  getMe(@CurrentActor() actor: SessionActor) {
    return this.usersService.getMe(actor);
  }

  @Patch()
  @ApiOperation({ summary: 'Update current display name or avatar key' })
  updateMe(@CurrentActor() actor: SessionActor, @Body() dto: UpdateProfileDto) {
    return this.usersService.updateMe(actor, dto);
  }
}
