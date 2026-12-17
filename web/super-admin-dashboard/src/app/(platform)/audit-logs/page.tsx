import { ScrollText } from 'lucide-react';
import { SectionPage } from '../section-page';

export const metadata = { title: 'Audit logs' };

export default function AuditLogsPage() {
  return (
    <SectionPage
      title="Audit logs"
      description="Who did what on the platform, and when."
      icon={ScrollText}
      coming="The platform audit log with filters."
    />
  );
}
