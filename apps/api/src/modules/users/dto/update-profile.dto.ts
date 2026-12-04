import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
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

export class ClaimGuestDto {
  @ApiProperty({ description: 'Signed guest access token previously held by this device' })
  @IsString()
  @MinLength(16)
  guestAccessToken!: string;
}
