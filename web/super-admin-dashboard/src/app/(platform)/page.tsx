import { Card, EmptyState } from '@gaarsi/ui';
import { Gauge } from 'lucide-react';
import { PageHeading } from './section-page';

export const metadata = { title: 'Overview' };

export default function OverviewPage() {
  return (
    <>
      <PageHeading title="Platform overview" description="GAARSI across every company." />
      <Card>
        <EmptyState
          icon={Gauge}
          title="Coming in a later update"
          description="Platform statistics: companies, deliveries, drivers and customers."
        />
      </Card>
    </>
  );
}
