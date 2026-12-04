import { AppLoggerService } from '../../common/logger/app-logger.service';
import { MailService } from './mail.service';

describe('MailService', () => {
  const originalEnv = process.env;

  beforeEach(() => {
    process.env = { ...originalEnv };
  });

  afterAll(() => {
    process.env = originalEnv;
  });

  it('skips SMTP gracefully in development when SMTP_HOST is unset', async () => {
    process.env.NODE_ENV = 'development';
    delete process.env.SMTP_HOST;

    const mailService = new MailService(new AppLoggerService());
    const res = await mailService.sendOtpEmail({
      to: 'player@example.com',
      otp: '123456',
      expiryMinutes: 5,
    });

    expect(res).toEqual({ delivered: false, mode: 'dev_no_smtp' });
  });

  it('renders branded HTML and plain-text OTP email using configured transport', async () => {
    process.env.NODE_ENV = 'test';
    process.env.APP_NAME = 'Playroom';
    process.env.SMTP_HOST = 'smtp.example.local';
    process.env.SMTP_FROM_EMAIL = 'no-reply@example.local';

    const mailService = new MailService(new AppLoggerService());
    const sendMailMock = jest.fn().mockResolvedValue({ messageId: 'msg-1' });
    (mailService as unknown as { transporter: { sendMail: jest.Mock } }).transporter = {
      sendMail: sendMailMock,
    };

    const res = await mailService.sendOtpEmail({
      to: 'alex@example.com',
      otp: '654321',
      expiryMinutes: 5,
    });

    expect(res).toEqual({ delivered: true, mode: 'smtp' });
    expect(sendMailMock).toHaveBeenCalledTimes(1);
    const call = sendMailMock.mock.calls[0][0] as {
      subject: string;
      text: string;
      html: string;
      to: string;
    };
    expect(call.to).toBe('alex@example.com');
    expect(call.subject).toBe('Your verification code');
    expect(call.text).toContain('Playroom');
    expect(call.text).toContain('654321');
    expect(call.text).toContain('If you did not request this, you can ignore this email.');
    expect(call.html).toContain('654321');
  });
});
