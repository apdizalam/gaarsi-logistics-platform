import { ChartColumn } from 'lucide-react';
import { SectionPage } from '../section-page';

export const metadata = { title: 'Reports' };

export default function ReportsPage() {
  return (
    <SectionPage
      title="Reports"
      description="How your deliveries are going."
      icon={ChartColumn}
      coming="Delivery totals, success rates and CSV export."
    />
  );
}
