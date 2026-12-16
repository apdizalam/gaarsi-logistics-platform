'use client';

import { useRouter } from 'next/navigation';
import { useState, type FormEvent } from 'react';

/** Posts to this dashboard's own /api/auth/login; tokens stay in httpOnly cookies. */
export function LoginForm() {
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const router = useRouter();

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    setBusy(true);
    setError(null);
    try {
      const res = await fetch('/api/auth/login', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ phone: form.get('phone'), password: form.get('password') }),
      });
      if (res.ok) {
        router.replace('/');
        router.refresh();
        return;
      }
      const body = (await res.json().catch(() => null)) as { error?: { message?: string } } | null;
      setError(body?.error?.message ?? 'Login failed. Please try again.');
    } catch {
      setError('GAARSI is not reachable right now. Please try again.');
    }
    setBusy(false);
  }

  return (
    <form onSubmit={submit} className="flex flex-col gap-4" aria-label="Log in">
      <label className="flex flex-col gap-1 text-sm font-medium">
        Phone number
        <input
          name="phone"
          type="tel"
          autoComplete="username"
          required
          className="rounded-md border border-border bg-background px-3 py-2 text-base font-normal"
        />
      </label>
      <label className="flex flex-col gap-1 text-sm font-medium">
        Password
        <input
          name="password"
          type="password"
          autoComplete="current-password"
          required
          className="rounded-md border border-border bg-background px-3 py-2 text-base font-normal"
        />
      </label>
      {error && (
        <p role="alert" data-testid="login-error" className="text-sm text-error">
          {error}
        </p>
      )}
      <button
        type="submit"
        disabled={busy}
        className="rounded-md bg-primary px-4 py-2 font-semibold text-primary-foreground disabled:opacity-60"
      >
        {busy ? 'Logging in…' : 'Log in'}
      </button>
    </form>
  );
}
