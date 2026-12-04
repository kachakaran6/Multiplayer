import { redactSensitive } from './app-logger.service';

describe('AppLoggerService redaction', () => {
  it('redacts OTP, tokens, passwords, and secrets recursively', () => {
    const input = {
      email: 'player@example.com',
      otp: '123456',
      nested: {
        smtpPass: 'super-secret',
        refreshToken: 'raw-refresh',
        authorization: 'Bearer abc',
        safeField: 'visible',
      },
    };

    const output = redactSensitive(input) as Record<string, unknown>;
    expect(output.email).toBe('player@example.com');
    expect(output.otp).toBe('[REDACTED]');
    expect(output.nested).toEqual({
      smtpPass: '[REDACTED]',
      refreshToken: '[REDACTED]',
      authorization: '[REDACTED]',
      safeField: 'visible',
    });
  });
});
