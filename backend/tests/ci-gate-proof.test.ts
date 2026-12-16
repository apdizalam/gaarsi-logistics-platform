// TEMPORARY (task 47): proves a failing test turns CI red. Removed in the next commit.
import { expect, it } from 'vitest';

it('intentionally fails to prove the CI gate', () => {
  expect(1 + 1).toBe(3);
});
