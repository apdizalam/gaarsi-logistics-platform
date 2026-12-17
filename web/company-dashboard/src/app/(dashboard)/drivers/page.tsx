import { Users } from 'lucide-react';
import { SectionPage } from '../section-page';

export const metadata = { title: 'Drivers' };

export default function DriversPage() {
  return (
    <SectionPage
      title="Drivers"
      description="Your company's drivers and their availability."
      icon={Users}
      coming="Adding drivers, their vehicles and who is online."
    />
  );
}
