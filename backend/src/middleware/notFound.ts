import type { RequestHandler } from 'express';
import { AppError } from '../utils/appError.js';

export const notFound: RequestHandler = (req, _res, next) => {
  next(new AppError(404, 'NOT_FOUND', `Route ${req.method} ${req.path} not found`));
};
