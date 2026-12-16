import { Router } from 'express';
import { requireAuth } from '../../middleware/auth.js';
import type { AuthService } from '../auth/auth.service.js';

/** The signed-in user's own profile and companies: apps use it to choose their navigation. */
export function createMeRouter(auth: AuthService): Router {
  const router = Router();
  router.use(requireAuth(auth));
  router.get('/', (req, res) => {
    const { memberships, userId, ...profile } = req.auth!;
    res.json({ user: { id: userId, ...profile }, memberships });
  });
  return router;
}
