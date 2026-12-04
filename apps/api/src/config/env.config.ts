export interface AppEnvConfig {
  appName: string;
  nodeEnv: string;
  port: number;
  databaseUrl: string;
  corsOrigins: string[];
  logLevel: string;
  jwtAccessSecret: string;
  jwtAccessTtl: string;
  jwtRefreshSecret: string;
  jwtRefreshTtl: string;
  guestTokenSecret: string;
  otpTtlSeconds: number;
  otpResendCooldownSeconds: number;
  otpMaxAttempts: number;
  otpMaxRequestsPerHour: number;
  enableTestOtp: boolean;
  testOtpCode: string;
  roomTtlSeconds: number;
  appDeepLinkBase: string;
  appCustomScheme: string;
  smtpHost: string;
  smtpPort: number;
  smtpSecure: boolean;
  smtpUser: string;
  smtpPass: string;
  smtpFromEmail: string;
  smtpFromName: string;
}

export function loadEnvConfig(): AppEnvConfig {
  const nodeEnv = process.env.NODE_ENV?.trim() || 'development';
  const corsRaw = process.env.CORS_ORIGINS?.trim() ?? '';
  const corsOrigins = corsRaw
    ? corsRaw
        .split(',')
        .map((v) => v.trim())
        .filter(Boolean)
    : [];

  return {
    appName: process.env.APP_NAME?.trim() || 'Playroom',
    nodeEnv,
    port: parseInt(process.env.PORT || '3000', 10) || 3000,
    databaseUrl:
      process.env.DATABASE_URL || 'postgresql://postgres:postgres@localhost:5432/game_platform',
    corsOrigins,
    logLevel: process.env.LOG_LEVEL?.trim() || 'info',
    jwtAccessSecret: process.env.JWT_ACCESS_SECRET || 'dev-insecure-access-secret-change-me',
    jwtAccessTtl: process.env.JWT_ACCESS_TTL || '15m',
    jwtRefreshSecret: process.env.JWT_REFRESH_SECRET || 'dev-insecure-refresh-secret-change-me',
    jwtRefreshTtl: process.env.JWT_REFRESH_TTL || '30d',
    guestTokenSecret: process.env.GUEST_TOKEN_SECRET || 'dev-insecure-guest-secret-change-me',
    otpTtlSeconds: parseInt(process.env.OTP_TTL_SECONDS || '300', 10) || 300,
    otpResendCooldownSeconds: parseInt(process.env.OTP_RESEND_COOLDOWN_SECONDS || '60', 10) || 60,
    otpMaxAttempts: parseInt(process.env.OTP_MAX_ATTEMPTS || '5', 10) || 5,
    otpMaxRequestsPerHour: parseInt(process.env.OTP_MAX_REQUESTS_PER_HOUR || '5', 10) || 5,
    // Static test OTP is strictly blocked in production even if ENABLE_TEST_OTP is set.
    enableTestOtp: nodeEnv !== 'production' && process.env.ENABLE_TEST_OTP === 'true',
    testOtpCode: '123456',
    roomTtlSeconds: parseInt(process.env.ROOM_TTL_SECONDS || '1800', 10) || 1800,
    appDeepLinkBase: process.env.APP_DEEP_LINK_BASE?.trim() || 'https://playroom.example.com/join',
    appCustomScheme: process.env.APP_CUSTOM_SCHEME?.trim() || 'playroom://join',
    smtpHost: process.env.SMTP_HOST?.trim() || '',
    smtpPort: parseInt(process.env.SMTP_PORT || '587', 10) || 587,
    smtpSecure: process.env.SMTP_SECURE === 'true',
    smtpUser: process.env.SMTP_USER?.trim() || '',
    smtpPass: process.env.SMTP_PASS || '',
    smtpFromEmail: process.env.SMTP_FROM_EMAIL?.trim() || 'no-reply@playroom.local',
    smtpFromName: process.env.SMTP_FROM_NAME?.trim() || 'Playroom',
  };
}
