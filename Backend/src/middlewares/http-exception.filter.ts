import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import type { Response } from 'express';
import { ErrorCode } from '../enums/error-code.enum.js';

interface ErrorBody {
  code: string;
  message: string;
  fields?: Record<string, string[]>;
}

/**
 * Format d'erreur unique de l'API (cahier des charges, section 10) :
 *   { "error": { "code": "...", "message": "...", "fields": { ... } } }
 * Les erreurs inattendues deviennent une 500 sans détail technique.
 */
@Catch()
export class HttpExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger(HttpExceptionFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const res = host.switchToHttp().getResponse<Response>();

    if (exception instanceof HttpException) {
      const status = exception.getStatus();
      res
        .status(status)
        .json({ error: this.toBody(status, exception.getResponse()) });
      return;
    }

    this.logger.error(
      exception instanceof Error ? exception.stack : String(exception),
    );
    res.status(HttpStatus.INTERNAL_SERVER_ERROR).json({
      error: {
        code: ErrorCode.InternalError,
        message: 'Une erreur interne est survenue.',
      },
    });
  }

  private toBody(status: number, payload: string | object): ErrorBody {
    const fallbackCode = HttpStatus[status] ?? 'ERROR';
    if (typeof payload === 'string')
      return { code: fallbackCode, message: payload };

    const p = payload as Partial<ErrorBody> & { message?: string | string[] };
    return {
      code: p.code ?? fallbackCode,
      message: Array.isArray(p.message)
        ? p.message.join(' ')
        : (p.message ?? fallbackCode),
      ...(p.fields ? { fields: p.fields } : {}),
    };
  }
}
