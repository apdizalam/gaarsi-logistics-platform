import { Settings } from 'lucide-react';
import { SectionPage } from '../section-page';

export const metadata = { title: 'Settings' };

export default function SettingsPage() {
  return (
    <SectionPage
      title="Settings"
      description="Your company profile and how it works on GAARSI."
      icon={Settings}
      coming="Profile, pricing, staff, integrations and the audit log."
    />
  );
}
