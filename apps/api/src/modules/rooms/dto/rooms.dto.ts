import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsIn, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';

export class CreateRoomDto {
  @ApiPropertyOptional({ example: 'tic-tac-toe', default: 'tic-tac-toe' })
  @IsOptional()
  @IsIn(['tic-tac-toe'])
  gameKey?: string;
}

export class JoinRoomDto {
  @ApiProperty({ example: 'K7M2P9' })
  @IsString()
  @MinLength(4)
  @MaxLength(128)
  code!: string;
}
