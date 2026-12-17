import { Package } from 'lucide-react';
import { SectionPage } from '../section-page';

export const metadata = { title: 'Deliveries' };

export default function DeliveriesPage() {
  return (
    <SectionPage
      title="Deliveries"
      description="Every delivery your company handles."
      icon={Package}
      coming="The list, delivery details and creating deliveries for customers."
    />
  );
}
