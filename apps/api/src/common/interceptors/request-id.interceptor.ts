import { CallHandler, ExecutionContext, Injectable, NestInterceptor } from '@nestjs/common';
import { randomUUID } from 'crypto';
import type { Request, Response } from 'express';
import { Observable, tap } from 'rxjs';
import { AppLoggerService } from '../logger/app-logger.service';

export interface RequestWithId extends Request {
  requestId?: string;
}

@Injectable()
export class RequestIdInterceptor implements NestInterceptor {
  constructor(private readonly logger: AppLoggerService) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    if (context.getType() !== 'http') {
      return next.handle();
    }

    const http = context.switchToHttp();
    const req = http.getRequest<RequestWithId>();
    const res = http.getResponse<Response>();

    const incomingId = req.headers['x-request-id'];
    const requestId =
      typeof incomingId === 'string' && incomingId.trim() ? incomingId.trim() : randomUUID();

    req.requestId = requestId;
    res.setHeader('x-request-id', requestId);

    const start = Date.now();
    return next.handle().pipe(
      tap({
        next: () => {
          const durationMs = Date.now() - start;
          this.logger.log(
            {
              event: 'http_request',
              requestId,
              method: req.method,
              path: req.originalUrl,
              statusCode: res.statusCode,
              durationMs,
            },
            'HTTP',
          );
        },
        error: () => {
          const durationMs = Date.now() - start;
          this.logger.warn(
            {
              event: 'http_request_error',
              requestId,
              method: req.method,
              path: req.originalUrl,
              durationMs,
            },
            'HTTP',
          );
        },
      }),
    );
  }
}
