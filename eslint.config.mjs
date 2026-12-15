import js from '@eslint/js';

export default [
  { ignores: ['**/node_modules/**', '**/dist/**', '**/build/**', '**/.next/**', 'mobile/**'] },
  js.configs.recommended,
];
