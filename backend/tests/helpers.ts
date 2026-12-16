import type { RateLimits } from '../src/middleware/rateLimit.js';

/** Limits high enough that tests making many requests from one IP never hit them. */
export const GENEROUS_LIMITS: RateLimits = {
  loginPerAccount: 1000,
  loginPerIp: 1000,
  registerPerIp: 1000,
  authPerIp: 1000,
  apiPerIp: 10_000,
};
