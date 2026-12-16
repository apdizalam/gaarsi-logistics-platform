import type { ErrorRequestHandler } from 'express';
import { AppError } from '../utils/appError.js';

/**
 * Central error handler. Responses follow `{ error: { code, message, details?, requestId } }`.
 * Unknown errors never leak details to the client.
 */
// Express identifies error handlers by their four-argument signature.
export const errorHandler: ErrorRequestHandler = (err, req, res, _next) => {
  const requestId = String(req.id ?? '');
  if (err instanceof AppError) {
    res.status(err.statusCode).json({
      error: {
        code: err.code,
        message: err.message,
        ...(err.details === undefined ? {} : { details: err.details }),
        requestId,
      },
    });
    return;
  }
  // Malformed JSON bodies from express.json().
  if ((err as { type?: string }).type === 'entity.parse.failed') {
    res.status(400).json({
      error: { code: 'VALIDATION_ERROR', message: 'Request body is not valid JSON', requestId },
    });
    return;
  }
  req.log.error({ err }, 'Unhandled error');
  res
    .status(500)
    .json({ error: { code: 'INTERNAL_ERROR', message: 'Internal server error', requestId } });
};
