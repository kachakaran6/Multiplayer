import { Body, Controller, Get, Header, HttpCode, HttpStatus, Param, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { SessionActor } from '../../common/auth/auth.types';
import { CurrentActor, Public } from '../../common/auth/session-auth.guard';
import { CreateRoomDto, JoinRoomDto } from './dto/rooms.dto';
import { RoomsService } from './rooms.service';

@ApiTags('Rooms')
@ApiBearerAuth()
@Controller('rooms')
export class RoomsController {
  constructor(private readonly roomsService: RoomsService) {}

  @Post()
  @ApiOperation({ summary: 'Create a private multiplayer room' })
  createRoom(@CurrentActor() actor: SessionActor, @Body() dto: CreateRoomDto) {
    return this.roomsService.createRoom(actor, dto);
  }

  @Post('join')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Join a waiting room using code or invite URI' })
  joinRoom(@CurrentActor() actor: SessionActor, @Body() dto: JoinRoomDto) {
    return this.roomsService.joinRoom(actor, dto);
  }

  @Get(':code')
  @ApiOperation({ summary: 'Fetch current room state by short code' })
  getRoomByCode(@CurrentActor() actor: SessionActor, @Param('code') code: string) {
    return this.roomsService.getRoomByCode(actor, code);
  }

  @Post(':id/cancel')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Cancel a waiting room (host only)' })
  cancelRoom(@CurrentActor() actor: SessionActor, @Param('id') id: string) {
    return this.roomsService.cancelRoom(actor, id);
  }
}

@ApiTags('DeepLinks')
@Public()
@Controller('join')
export class JoinFallbackController {
  constructor(private readonly roomsService: RoomsService) {}

  @Get(':code')
  @Header('Content-Type', 'text/html; charset=utf-8')
  @ApiOperation({ summary: 'Browser deep-link fallback page for QR invite links' })
  joinFallback(@Param('code') code: string) {
    return this.roomsService.renderJoinFallbackHtml(code);
  }
}
