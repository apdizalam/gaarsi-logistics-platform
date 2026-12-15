import { readFileSync } from 'node:fs';

// Resolves to backend/package.json from both src/config (dev, tests) and dist/config (build).
const pkgUrl = new URL('../../package.json', import.meta.url);
const pkg = JSON.parse(readFileSync(pkgUrl, 'utf8')) as { version: string };

export const APP_VERSION: string = pkg.version;
