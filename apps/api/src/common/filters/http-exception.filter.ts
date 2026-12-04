import { ArgumentsHost, Catch, ExceptionFilter, HttpException, HttpStatus } from '@nestjs/common';
import type { Response } from 'express';
import type { RequestWithId } from '../interceptors/request-id.interceptor';

@Catch()
export class GlobalHttpExceptionFilter implements ExceptionFilter {
  catch(exception: unknown, host: ArgumentsHost): void {
    if (host.getType() !== 'http') {
      return;
    }

    const ctx = host.switchToHttp();
    const res = ctx.getResponse<Response>();
    const req = ctx.getRequest<RequestWithId>();

    let statusCode = HttpStatus.INTERNAL_SERVER_ERROR;
    let errorCode = 'INTERNAL_ERROR';
    let message = 'Something went wrong. Please try again.';

    if (exception instanceof HttpException) {
      statusCode = exception.getStatus();
      const body = exception.getResponse();
      if (typeof body === 'string') {
        message = body;
      } else if (typeof body === 'object' && body !== null) {
        const record = body as Record<string, unknown>;
        if (typeof record.errorCode === 'string') {
          errorCode = record.errorCode;
        } else if (typeof record.error === 'string') {
          errorCode = record.error.toUpperCase().replace(/\s+/g, '_');
        }
        if (Array.isArray(record.message)) {
          message = String(record.message[0] ?? message);
        } else if (typeof record.message === 'string') {
          message = record.message;
        }
      }
    }

    res.status(statusCode).json({
      statusCode,
      errorCode,
      message,
      requestId: req.requestId ?? null,
      timestamp: new Date().toISOString(),
    });
  }
}
