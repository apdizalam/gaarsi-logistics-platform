import { Building2 } from 'lucide-react';
import { SectionPage } from '../section-page';

export const metadata = { title: 'Companies' };

export default function CompaniesPage() {
  return (
    <SectionPage
      title="Companies"
      description="Every delivery company on GAARSI and new applications."
      icon={Building2}
      coming="The company list, applications to approve or reject, and suspending or reactivating a company."
    />
  );
}
