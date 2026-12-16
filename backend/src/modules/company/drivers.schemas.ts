import { z } from 'zod';
import { phone } from '../auth/auth.schemas.js';

export const createDriverSchema = z.strictObject({
  fullName: z.string().trim().min(1, 'is required').max(120),
  phone,
  vehicleType: z.string().trim().min(2).max(40),
  plateNumber: z
    .string()
    .trim()
    .min(2)
    .max(20)
    .optional()
    .or(z.literal('').transform(() => undefined)),
  preferredLanguage: z.enum(['so', 'en']).optional(),
});

export type CreateDriverInput = z.infer<typeof createDriverSchema>;
