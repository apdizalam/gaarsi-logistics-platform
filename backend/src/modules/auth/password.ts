import { Algorithm, hash, verify } from '@node-rs/argon2';

// Argon2id with the OWASP-recommended minimum: 19 MiB memory, 2 iterations, 1 lane (SEC-01).
const OPTIONS = { algorithm: Algorithm.Argon2id, memoryCost: 19_456, timeCost: 2, parallelism: 1 };

export function hashPassword(password: string): Promise<string> {
  return hash(password, OPTIONS);
}

export async function verifyPassword(passwordHash: string, password: string): Promise<boolean> {
  try {
    return await verify(passwordHash, password);
  } catch {
    return false; // malformed hash: treat as a failed check, never as an error to the client
  }
}

// A real hash of a random value, used when the phone is unknown so a failed login takes the same
// time whether or not the account exists.
let dummyHash: Promise<string> | undefined;
export function dummyPasswordHash(): Promise<string> {
  dummyHash ??= hashPassword(crypto.randomUUID());
  return dummyHash;
}
