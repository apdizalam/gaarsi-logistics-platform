import { Button } from '@gaarsi/ui';
import { LogOut } from 'lucide-react';
import { companyOf, companyPolicy } from '@gaarsi/web-auth';
import { requireSession } from '@gaarsi/web-auth/next';
import { Suspense } from 'react';

/** Re-checks the session on the server (the proxy already did; this is defence in depth). */
async function Overview() {
  const me = await requireSession(companyPolicy);
  const company = companyOf(me);
  return (
    <>
      <header className="flex items-center justify-between border-b border-border px-8 py-4">
        <div>
          <p className="font-display text-xl font-bold text-primary">GAARSI</p>
          <p className="text-sm text-muted-foreground">Company Dashboard</p>
        </div>
        <form action="/api/auth/logout" method="post">
          <Button type="submit" variant="secondary" size="sm" icon={LogOut}>
            Log out
          </Button>
        </form>
      </header>
      <section className="flex flex-col gap-2 p-8">
        <h1 className="text-2xl font-semibold" data-testid="company-name">
          {company?.companyName}
        </h1>
        <p data-testid="signed-in-as">
          Signed in as {me.user.fullName} (
          {company?.role === 'COMPANY_ADMIN' ? 'Company Admin' : 'Staff'})
        </p>
        <p className="text-sm text-muted-foreground">
          Deliveries, drivers and reports arrive in later tasks.
        </p>
      </section>
    </>
  );
}

export default function Home() {
  return (
    <main className="flex flex-1 flex-col">
      <Suspense fallback={<p className="p-8 text-muted-foreground">Loading…</p>}>
        <Overview />
      </Suspense>
    </main>
  );
}
