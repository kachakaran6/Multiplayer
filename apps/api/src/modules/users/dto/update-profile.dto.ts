import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsOptional, IsString, MaxLength, MinLength } from 'class-validator';

export class UpdateProfileDto {
  @ApiPropertyOptional({ example: 'Samira' })
  @IsOptional()
  @IsString()
  @MinLength(2)
  @MaxLength(24)
  displayName?: string;

  @ApiPropertyOptional({ example: 'aurora_crest' })
  @IsOptional()
  @IsString()
  @MinLength(2)
  @MaxLength(32)
  avatarKey?: string;
}
