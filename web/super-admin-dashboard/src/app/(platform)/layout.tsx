import { Button } from '@gaarsi/ui';
import { LogOut, ShieldCheck } from 'lucide-react';
import { Suspense } from 'react';
import { currentAdmin } from '../../lib/session';
import { PlatformNav } from './platform-nav';

/** Who is signed in, and Log out. Reads the session, so it streams in. */
async function AdminHeader() {
  const me = await currentAdmin();
  return (
    <header className="flex flex-wrap items-center justify-between gap-4 border-b border-border bg-surface px-6 py-3 md:px-8">
      <div className="flex min-w-0 items-center gap-3">
        <ShieldCheck aria-hidden size={24} strokeWidth={1.75} className="shrink-0 text-navy" />
        <div className="min-w-0">
          <p className="font-display text-lg font-bold text-navy">GAARSI platform</p>
          <p data-testid="signed-in-as" className="text-sm text-muted-foreground">
            Signed in as {me.user.fullName} (Super Admin)
          </p>
        </div>
      </div>
      <form action="/api/auth/logout" method="post">
        <Button type="submit" variant="secondary" size="sm" icon={LogOut}>
          Log out
        </Button>
      </form>
    </header>
  );
}

function HeaderPlaceholder() {
  return <div aria-hidden className="h-[61px] border-b border-border bg-surface" />;
}

/**
 * Every signed-in page of the Super Admin Dashboard. The proxy has already refused anyone who
 * is not a Super Admin; the header checks the session again on the server.
 */
export default function PlatformLayout({ children }: LayoutProps<'/'>) {
  return (
    <div className="flex min-h-screen flex-1 flex-col md:flex-row">
      <a
        href="#main"
        className="sr-only z-50 rounded-md bg-surface px-3 py-2 text-navy focus:not-sr-only focus:absolute focus:top-2 focus:left-2"
      >
        Skip to content
      </a>
      <PlatformNav />
      <div className="flex min-w-0 flex-1 flex-col">
        <Suspense fallback={<HeaderPlaceholder />}>
          <AdminHeader />
        </Suspense>
        <main
          id="main"
          tabIndex={-1}
          className="flex flex-1 flex-col gap-6 p-6 outline-none md:p-8"
        >
          {children}
        </main>
      </div>
    </div>
  );
}
