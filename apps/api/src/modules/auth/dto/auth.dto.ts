import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, IsString, Length, Matches } from 'class-validator';

export class RequestOtpDto {
  @ApiProperty({ example: 'player@example.com' })
  @IsEmail({}, { message: 'Enter a valid email address.' })
  email!: string;
}

export class VerifyOtpDto {
  @ApiProperty({ example: 'player@example.com' })
  @IsEmail({}, { message: 'Enter a valid email address.' })
  email!: string;

  @ApiProperty({ example: '482910' })
  @IsString()
  @Length(6, 6, { message: 'Enter the 6-digit verification code.' })
  @Matches(/^\d{6}$/, { message: 'Verification code must be 6 digits.' })
  code!: string;
}

export class RefreshTokenDto {
  @ApiProperty()
  @IsString()
  refreshToken!: string;
}

export class LogoutDto {
  @ApiProperty()
  @IsString()
  refreshToken!: string;
}
