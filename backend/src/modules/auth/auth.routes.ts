import { Router } from 'express';
import { validate } from '../../utils/validate.js';
import { loginSchema, refreshSchema, registerSchema } from './auth.schemas.js';
import type { AuthService } from './auth.service.js';

export function createAuthRouter(auth: AuthService): Router {
  const router = Router();
  // Responses carry tokens: never cache them.
  router.use((_req, res, next) => {
    res.set('Cache-Control', 'no-store');
    next();
  });

  router.post('/register', async (req, res) => {
    const input = validate(registerSchema, req.body);
    res.status(201).json(await auth.register(input, { ip: req.ip }));
  });

  router.post('/login', async (req, res) => {
    const input = validate(loginSchema, req.body);
    res.status(200).json(await auth.login(input, { ip: req.ip }));
  });

  router.post('/refresh', async (req, res) => {
    const input = validate(refreshSchema, req.body);
    res.status(200).json(await auth.refresh(input, { ip: req.ip }));
  });

  router.post('/logout', async (req, res) => {
    const input = validate(refreshSchema, req.body);
    await auth.logout(input, { ip: req.ip });
    res.status(204).end();
  });

  return router;
}
