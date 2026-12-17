import { SlidersHorizontal } from 'lucide-react';
import { SectionPage } from '../section-page';

export const metadata = { title: 'Platform configuration' };

export default function ConfigurationPage() {
  return (
    <SectionPage
      title="Platform configuration"
      description="Settings that apply to the whole platform."
      icon={SlidersHorizontal}
      coming="AI settings, limits, feature flags and the service area."
    />
  );
}
