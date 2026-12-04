import { IsInt, IsOptional, IsString, Max, Min, MinLength } from 'class-validator';

export class RoomJoinSocketDto {
  @IsString()
  @MinLength(4)
  roomCode!: string;

  @IsOptional()
  @IsString()
  clientRequestId?: string;
}

export class GameMoveSocketDto {
  @IsString()
  matchId!: string;

  @IsInt()
  @Min(0)
  @Max(8)
  cellIndex!: number;

  @IsInt()
  @Min(0)
  expectedMoveNumber!: number;

  @IsString()
  @MinLength(4)
  idempotencyKey!: string;
}

export class RematchRequestSocketDto {
  @IsString()
  matchId!: string;

  @IsOptional()
  @IsString()
  clientRequestId?: string;
}

export class GameLeaveSocketDto {
  @IsString()
  roomId!: string;

  @IsOptional()
  @IsString()
  clientRequestId?: string;
}
