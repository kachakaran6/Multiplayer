import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import nodemailer from 'nodemailer';
import type { Transporter } from 'nodemailer';
import { AppLoggerService } from '../../common/logger/app-logger.service';
import { loadEnvConfig } from '../../config/env.config';

export interface OtpEmailPayload {
  to: string;
  otp: string;
  expiryMinutes: number;
}

@Injectable()
export class MailService {
  private transporter: Transporter | null = null;

  constructor(private readonly logger: AppLoggerService) {}

  async sendOtpEmail(payload: OtpEmailPayload): Promise<{ delivered: boolean; mode: string }> {
    const config = loadEnvConfig();
    const subject = 'Your verification code';
    const appName = config.appName;
    const expiryText = `${payload.expiryMinutes} minute${payload.expiryMinutes === 1 ? '' : 's'}`;

    const text = [
      `${appName}`,
      '',
      `Your verification code is: ${payload.otp}`,
      '',
      `This code expires in ${expiryText}.`,
      'If you did not request this, you can ignore this email.',
    ].join('\n');

    const html = `<!doctype html>
<html>
  <body style="margin:0;padding:24px;background:#f6f6f4;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;color:#141619;">
    <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="max-width:480px;margin:0 auto;background:#ffffff;border:1px solid #e0e2e6;border-radius:14px;padding:32px;">
      <tr>
        <td>
          <p style="margin:0 0 8px;font-size:13px;font-weight:700;letter-spacing:0.08em;text-transform:uppercase;color:#5a606d;">${this.escapeHtml(appName)}</p>
          <h1 style="margin:0 0 16px;font-size:22px;line-height:1.25;color:#141619;">Your verification code</h1>
          <p style="margin:0 0 20px;font-size:15px;line-height:1.5;color:#5a606d;">Enter this one-time code to continue signing in:</p>
          <div style="margin:0 0 20px;padding:16px 20px;background:#f2f4fa;border-radius:10px;text-align:center;font-size:32px;font-weight:800;letter-spacing:8px;color:#141619;">
            ${this.escapeHtml(payload.otp)}
          </div>
          <p style="margin:0 0 12px;font-size:14px;line-height:1.5;color:#141619;">This code expires in <strong>${this.escapeHtml(expiryText)}</strong>.</p>
          <p style="margin:0;font-size:13px;line-height:1.5;color:#5a606d;">If you did not request this, you can ignore this email.</p>
        </td>
      </tr>
    </table>
  </body>
</html>`;

    if (!config.smtpHost) {
      if (config.nodeEnv === 'production') {
        this.logger.error({ event: 'smtp_unconfigured' }, undefined, 'MailService');
        throw new ServiceUnavailableException({
          errorCode: 'EMAIL_DELIVERY_UNAVAILABLE',
          message: 'Verification email service is not configured right now.',
        });
      }

      this.logger.log(
        {
          event: 'otp_email_skipped_dev',
          reason: 'SMTP_HOST not configured in development/test',
        },
        'MailService',
      );
      return { delivered: false, mode: 'dev_no_smtp' };
    }

    const transporter = this.getOrCreateTransporter();
    const fromName = config.smtpFromName || appName;
    const fromEmail = config.smtpFromEmail || config.smtpUser;

    await transporter.sendMail({
      from: `"${fromName}" <${fromEmail}>`,
      to: payload.to,
      subject,
      text,
      html,
    });

    this.logger.log(
      {
        event: 'otp_email_sent',
        smtpHost: config.smtpHost,
      },
      'MailService',
    );

    return { delivered: true, mode: 'smtp' };
  }

  private getOrCreateTransporter(): Transporter {
    if (this.transporter) return this.transporter;
    const config = loadEnvConfig();
    this.transporter = nodemailer.createTransport({
      host: config.smtpHost,
      port: config.smtpPort,
      secure: config.smtpSecure,
      auth: config.smtpUser
        ? {
            user: config.smtpUser,
            pass: config.smtpPass,
          }
        : undefined,
    });
    return this.transporter;
  }

  private escapeHtml(value: string): string {
    return value
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }
}
