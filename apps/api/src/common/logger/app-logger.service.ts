import { Injectable, LoggerService } from '@nestjs/common';

const SENSITIVE_KEYS = new Set([
  'otp',
  'code',
  'password',
  'pass',
  'smtppass',
  'token',
  'accesstoken',
  'refreshtoken',
  'secret',
  'authorization',
  'cookie',
]);

export function redactSensitive(value: unknown): unknown {
  if (value === null || value === undefined) return value;
  if (Array.isArray(value)) {
    return value.map(redactSensitive);
  }
  if (typeof value === 'object') {
    const output: Record<string, unknown> = {};
    for (const [key, val] of Object.entries(value as Record<string, unknown>)) {
      if (SENSITIVE_KEYS.has(key.toLowerCase())) {
        output[key] = '[REDACTED]';
      } else {
        output[key] = redactSensitive(val);
      }
    }
    return output;
  }
  return value;
}

@Injectable()
export class AppLoggerService implements LoggerService {
  log(message: unknown, context?: string): void {
    this.write('INFO', message, context);
  }

  error(message: unknown, trace?: string, context?: string): void {
    this.write('ERROR', message, context, trace);
  }

  warn(message: unknown, context?: string): void {
    this.write('WARN', message, context);
  }

  debug(message: unknown, context?: string): void {
    if (process.env.LOG_LEVEL === 'debug') {
      this.write('DEBUG', message, context);
    }
  }

  verbose(message: unknown, context?: string): void {
    if (process.env.LOG_LEVEL === 'verbose') {
      this.write('VERBOSE', message, context);
    }
  }

  private write(level: string, message: unknown, context?: string, trace?: string): void {
    const payload: Record<string, unknown> = {
      timestamp: new Date().toISOString(),
      level,
      context: context || 'App',
      message: typeof message === 'object' ? redactSensitive(message) : String(message),
    };
    if (trace && process.env.NODE_ENV !== 'production') {
      payload.trace = trace;
    }
    process.stdout.write(`${JSON.stringify(payload)}\n`);
  }
}
