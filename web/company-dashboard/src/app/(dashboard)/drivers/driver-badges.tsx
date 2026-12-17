import { cn } from '@gaarsi/ui';
import { Ban, Circle, CircleCheck, KeyRound, type LucideIcon } from 'lucide-react';
import type { Driver } from '../../../lib/drivers';

/** A small label: icon plus words, never colour alone (doc 02). */
function Badge({
  icon: Icon,
  label,
  className,
}: {
  icon: LucideIcon;
  label: string;
  className: string;
}) {
  return (
    <span
      className={cn(
        'inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-semibold whitespace-nowrap',
        className,
      )}
    >
      <Icon aria-hidden size={14} strokeWidth={2} />
      {label}
    </span>
  );
}

export function AvailabilityBadge({ driver }: { driver: Driver }) {
  return driver.availability === 'ONLINE' ? (
    <Badge icon={CircleCheck} label="Online" className="bg-success-surface text-success-text" />
  ) : (
    <Badge icon={Circle} label="Offline" className="bg-muted text-muted-foreground" />
  );
}

export function AccountBadge({ driver }: { driver: Driver }) {
  if (driver.membershipStatus === 'DISABLED')
    return <Badge icon={Ban} label="Deactivated" className="bg-error-surface text-error-text" />;
  if (driver.awaitingFirstLogin)
    return (
      <Badge
        icon={KeyRound}
        label="Awaiting first login"
        className="bg-info-surface text-info-text"
      />
    );
  return <Badge icon={CircleCheck} label="Active" className="bg-navy-surface text-navy" />;
}
