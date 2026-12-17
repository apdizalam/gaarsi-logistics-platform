import { Map } from 'lucide-react';
import { SectionPage } from '../section-page';

export const metadata = { title: 'Live map' };

export default function LiveMapPage() {
  return (
    <SectionPage
      title="Live map"
      description="Active deliveries and driver positions."
      icon={Map}
      coming="A live map of your active deliveries and drivers."
    />
  );
}
