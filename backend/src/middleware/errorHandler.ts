import type { ErrorRequestHandler } from 'express';
import { AppError } from '../utils/appError.js';

/** Central error handler. Unknown errors never leak details to the client. */
// Express identifies error handlers by their four-argument signature.
export const errorHandler: ErrorRequestHandler = (err, req, res, _next) => {
  if (err instanceof AppError) {
    res.status(err.statusCode).json({ error: { code: err.code, message: err.message } });
    return;
  }
  req.log.error({ err }, 'Unhandled error');
  res.status(500).json({ error: { code: 'INTERNAL_ERROR', message: 'Internal server error' } });
};
