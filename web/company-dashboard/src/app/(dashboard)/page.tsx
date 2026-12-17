import { Card, EmptyState } from '@gaarsi/ui';
import { LayoutDashboard } from 'lucide-react';
import { Suspense } from 'react';
import { currentUser } from '../../lib/session';
import { PageHeading } from './section-page';

export const metadata = { title: 'Overview' };

async function Welcome() {
  const { me } = await currentUser();
  return <p className="text-foreground">Welcome back, {me.user.fullName.split(' ')[0]}.</p>;
}

export default function OverviewPage() {
  return (
    <>
      <PageHeading title="Overview" description="Today's deliveries at a glance." />
      <Suspense fallback={<p className="text-muted-foreground">Loading…</p>}>
        <Welcome />
      </Suspense>
      <Card>
        <EmptyState
          icon={LayoutDashboard}
          title="Coming in a later update"
          description="Delivery counts, drivers online and deliveries waiting for a driver."
        />
      </Card>
    </>
  );
}
