import { Users } from 'lucide-react';
import { SectionPage } from '../section-page';

export const metadata = { title: 'Users' };

export default function UsersPage() {
  return (
    <SectionPage
      title="Users"
      description="Everyone with a GAARSI account."
      icon={Users}
      coming="Searching users, deactivating accounts and ending their sessions."
    />
  );
}
