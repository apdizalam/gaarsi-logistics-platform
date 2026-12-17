import { UserRoundCheck } from 'lucide-react';
import { SectionPage } from '../section-page';

export const metadata = { title: 'Assign' };

export default function AssignPage() {
  return (
    <SectionPage
      title="Assign"
      description="Pending deliveries waiting for a driver."
      icon={UserRoundCheck}
      coming="The queue of pending deliveries with the nearest eligible drivers."
    />
  );
}
